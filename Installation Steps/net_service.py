import os


import soundfile as sf
import numpy as np
from pathlib import Path
import sys

now_dir = os.getcwd()
sys.path.append(now_dir)

from fastapi import FastAPI, HTTPException, Query, UploadFile, File
from starlette.responses import FileResponse, JSONResponse
from typing import Optional, List
from urllib.parse import quote
from pydantic import BaseModel
import logging
import shutil  # 别忘了引入 shutil
import uvicorn
# 导入人声分离 uvr 函数
from infer.modules.uvr5.modules import uvr

# === ✅ 设置日志输出到控制台，并打印所有级别 ===
logging.basicConfig(
    level=logging.DEBUG,  # 打印所有级别的日志
    format="%(asctime)s - %(levelname)s - %(name)s - %(message)s",
    handlers=[logging.StreamHandler()]  # 输出到控制台
)
logging.getLogger("numba").setLevel(logging.WARNING)
logging.getLogger("httpx").setLevel(logging.WARNING)
logger = logging.getLogger(__name__)



tmp = os.path.join(now_dir, "TEMP")
shutil.rmtree(tmp, ignore_errors=True)
shutil.rmtree("%s/runtime/Lib/site-packages/infer_pack" % (now_dir), ignore_errors=True)
shutil.rmtree("%s/runtime/Lib/site-packages/uvr5_pack" % (now_dir), ignore_errors=True)
os.makedirs(tmp, exist_ok=True)




# 创建 FastAPI 应用
app = FastAPI(
    title="RVC Model Manager",
    description="FastAPI 后端接口，用于管理 RVC 模型和索引文件，并提供人声分离功能"
)

# 关键路径配置
RVC_ROOT = os.path.dirname(os.path.abspath(__file__))
WEIGHT_ROOT = os.path.join(RVC_ROOT, "assets", "weights")
INDEX_ROOT = os.path.join(RVC_ROOT, "assets", "indices")
OUTSIDE_INDEX_ROOT = os.path.join(RVC_ROOT, "logs")
UVR5_ROOT = os.path.join(RVC_ROOT, "assets", "uvr5_weights") 


# 创建临时目录
os.environ["TEMP"] = tmp
tmp = os.path.join(now_dir, "TEMP")
shutil.rmtree(tmp, ignore_errors=True)
# tmp = os.path.join(now_dir, "TEMP")
# shutil.rmtree(tmp, ignore_errors=True)
# 请求体模型
class VocalSeparationRequest(BaseModel):
    audio_file: str

@app.get("/list_models")
async def list_models():
    try:
        models, indexes, uvr5_models = [], [], []

        if os.path.exists(WEIGHT_ROOT):
            for name in os.listdir(WEIGHT_ROOT):
                if name.endswith(".pth") and not name.startswith("."):
                    models.append(name)

        for root_dir in [INDEX_ROOT, OUTSIDE_INDEX_ROOT]:
            if not os.path.exists(root_dir):
                continue
            for root, _, files in os.walk(root_dir):
                for name in files:
                    if name.endswith(".index") and "trained" not in name:
                        rel_path = os.path.relpath(os.path.join(root, name), start=RVC_ROOT)
                        indexes.append(rel_path.replace("\\", "/"))

        if os.path.exists(UVR5_ROOT):
            for name in os.listdir(UVR5_ROOT):
                if name.endswith(".pth") or "onnx" in name:
                    uvr5_models.append(name.replace(".pth", ""))

        return {
            "models": sorted(models),
            "indexes": sorted(indexes),
            "uvr5_models": sorted(uvr5_models)
        }
    except Exception as e:
        logger.error(f"扫描文件时出错: {str(e)}")
        return JSONResponse(status_code=500, content={"error": f"扫描文件时出错: {str(e)}"})

@app.get("/get_file_link")
async def get_file_link(file_path: str = Query(...)):
    try:
        if not os.path.isabs(file_path):
            raise HTTPException(status_code=400, detail="必须提供绝对路径")
        if not os.path.exists(file_path):
            raise HTTPException(status_code=404, detail="文件不存在")
        if not os.path.isfile(file_path):
            raise HTTPException(status_code=400, detail="路径不是一个文件")

        file_name = os.path.basename(file_path)
        file_size = os.path.getsize(file_path)
        ext = os.path.splitext(file_name)[1].lower()
        content_type = {
            ".wav": "audio/wav",
            ".mp3": "audio/mpeg",
            ".flac": "audio/flac",
            ".ogg": "audio/ogg"
        }.get(ext, "application/octet-stream")

        encoded_name = quote(file_name)
        download_url = f"/download_file?path={quote(file_path)}&name={encoded_name}"
        return {
            "download_url": download_url,
            "file_name": file_name,
            "file_size": file_size,
            "content_type": content_type
        }
    except Exception as e:
        logger.error(f"处理文件时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"处理文件时出错: {str(e)}")

@app.get("/download_file")
async def download_file(path: str, name: Optional[str] = None, play: bool = False):
    try:
        if not os.path.isabs(path):
            raise HTTPException(status_code=400, detail="必须提供绝对路径")
        if not os.path.exists(path):
            raise HTTPException(status_code=404, detail="文件不存在")
        if not os.path.isfile(path):
            raise HTTPException(status_code=400, detail="路径不是一个文件")

        headers = {}
        if play:
            headers["Content-Disposition"] = "inline"
        else:
            filename = name or os.path.basename(path)
            headers["Content-Disposition"] = f"attachment; filename={filename}"

        ext = os.path.splitext(path)[1].lower()
        media_type = {
            ".wav": "audio/wav",
            ".mp3": "audio/mpeg",
            ".flac": "audio/flac",
            ".ogg": "audio/ogg"
        }.get(ext, "application/octet-stream")

        return FileResponse(path, media_type=media_type, headers=headers)
    except Exception as e:
        logger.error(f"下载文件时出错: {str(e)}")
        raise HTTPException(status_code=500, detail=f"下载文件时出错: {str(e)}")

# POST API：执行人声分离
@app.post("/vocal_separation")
async def vocal_separation_endpoint(request: VocalSeparationRequest):
    try:
        audio_file = str(Path(request.audio_file).resolve())
        logger.info(f"规范化后的音频路径: {audio_file}")

        if not os.path.exists(audio_file):
            raise HTTPException(status_code=400, detail=f"音频文件不存在: {audio_file}")

        if os.path.exists(tmp):
            shutil.rmtree(tmp)
            logger.info(f"已清空临时目录: {tmp}")
        os.makedirs(tmp, exist_ok=True)

        filename = os.path.basename(audio_file)
        temp_file_path = os.path.join(tmp, filename)
        shutil.copy2(audio_file, temp_file_path)
        logger.info(f"已将文件复制到临时目录: {temp_file_path}")

        result, output_files = vocal_separation(temp_file_path)

        base_dir = os.path.abspath(now_dir)
        formatted_files = {
            "instrumental": "",
            "vocal": ""
        }

        for file in output_files:
            full_path = os.path.join(base_dir, file["path"]).replace('/', '\\')
            if filename.split('.')[0] in full_path:
                if file["type"] == "instrumental" and not formatted_files["instrumental"]:
                    formatted_files["instrumental"] = full_path
                elif file["type"] == "vocal" and not formatted_files["vocal"]:
                    formatted_files["vocal"] = full_path

        return JSONResponse(
            status_code=200,
            content={
                "result": result,
                "output_files": formatted_files,
                "input_file": audio_file
            }
        )
    except Exception as e:
        logger.error(f"处理人声分离请求时出错: {str(e)}")
        return JSONResponse(status_code=500, content={"error": f"处理请求时出错: {str(e)}"})

    try:
        audio_file = str(Path(request.audio_file).resolve())
        logger.info(f"规范化后的音频路径: {audio_file}")

        if not os.path.exists(audio_file):
            raise HTTPException(status_code=400, detail=f"音频文件不存在: {audio_file}")

        if os.path.exists(tmp):
            shutil.rmtree(tmp)
            logger.info(f"已清空临时目录: {tmp}")
        os.makedirs(tmp, exist_ok=True)

        filename = os.path.basename(audio_file)
        temp_file_path = os.path.join(tmp, filename)
        shutil.copy2(audio_file, temp_file_path)
        logger.info(f"已将文件复制到临时目录: {temp_file_path}")

        result, output_files = vocal_separation(temp_file_path)

        # 获取当前工作目录的绝对路径
        base_dir = os.path.abspath(now_dir)
        
        formatted_files = []
        seen_files = set()  # 用于去重
        
        for file in output_files:
            # 构建完整绝对路径
            full_path = os.path.join(base_dir, file["path"]).replace('/', '\\')
            
            # 只保留与输入文件名相关的文件
            if filename.split('.')[0] in full_path and full_path not in seen_files:
                seen_files.add(full_path)
                formatted_files.append({
                    "file_type": file["type"],
                    "file_path": full_path,
                    "download_url": f"/download_file?path={quote(full_path)}"
                })

        return JSONResponse(
            status_code=200,
            content={
                "result": result, 
                "output_files": formatted_files,
                "input_file": audio_file
            }
        )
    except Exception as e:
        logger.error(f"处理人声分离请求时出错: {str(e)}")
        return JSONResponse(status_code=500, content={"error": f"处理请求时出错: {str(e)}"})
def vocal_separation(audio_file: str):
    try:
        weight_uvr5_root = os.getenv("weight_uvr5_root") or os.path.join(RVC_ROOT, "assets", "uvr5_weights")
        os.environ["weight_uvr5_root"] = weight_uvr5_root
        model_name = "HP3_all_vocals"
        model_path = os.path.join(weight_uvr5_root, model_name + ".pth")
        if not os.path.exists(model_path):
            return f"模型文件不存在: {model_path}", []
        if not os.path.exists(audio_file):
            return f"音频文件不存在: {audio_file}", []
        
        # 创建输出目录
        output_dir = "opt"
        os.makedirs(output_dir, exist_ok=True)
        
        # 执行人声分离
        agg = 20
        output_format = "wav"
        result_gen = uvr(
            model_name,
            tmp.replace("\\", "/"),
            output_dir,  # vocal输出目录
            None,
            output_dir,  # instrumental输出目录
            agg,
            output_format
        )
        
        result = ""
        for r in result_gen:
            result = r
        
        # 修正文件收集逻辑
        output_files = []
        base_name = os.path.basename(audio_file).split('.')[0]
        
        # 预期生成的文件名模式
        vocal_pattern = f"vocal_{base_name}*.wav"
        inst_pattern = f"instrument_{base_name}*.wav"
        
        # 扫描输出目录
        for file in os.listdir(output_dir):
            file_path = os.path.join(output_dir, file)
            if file.startswith(f"vocal_{base_name}") and file.endswith(".wav"):
                output_files.append({"type": "vocal", "path": file_path.replace('\\', '/')})
            elif file.startswith(f"instrument_{base_name}") and file.endswith(".wav"):
                output_files.append({"type": "instrumental", "path": file_path.replace('\\', '/')})
        
        return result, output_files
    except Exception as e:
        logger.error(f"人声分离出错: {str(e)}")
        return f"人声分离出错: {str(e)}", []

@app.get("/merge_audio")
async def merge_audio(
    vocal_path: str = Query(..., description="人声音频文件的绝对路径"),
    instrumental_path: str = Query(..., description="伴奏音频文件的绝对路径")
):
    try:
        logger.info("开始处理音频合并请求")

        # 判断 ffmpeg 是否可用
        logger.debug("检查 ffmpeg 是否可用...")
        if os.system("ffmpeg -version >nul 2>&1") != 0:
            raise HTTPException(status_code=500, detail="ffmpeg 未安装或未配置到环境变量")

        # 检查输入路径是否合法
        for path in [vocal_path, instrumental_path]:
            if not os.path.isabs(path):
                raise HTTPException(status_code=400, detail=f"路径不是绝对路径: {path}")
            if not os.path.exists(path):
                raise HTTPException(status_code=404, detail=f"文件不存在: {path}")
            if not os.path.isfile(path):
                raise HTTPException(status_code=400, detail=f"路径不是一个文件: {path}")

        logger.info(f"人声路径: {vocal_path}")
        logger.info(f"伴奏路径: {instrumental_path}")

        # 合成后的输出路径
        final_output_dir = os.path.join(now_dir, "TEMP", "final")
        os.makedirs(final_output_dir, exist_ok=True)

        base_name = os.path.basename(vocal_path).split('.')[0]
        output_filename = f"merged_{base_name}.wav"
        output_path = os.path.join(final_output_dir, output_filename)

        # 使用 ffmpeg 合并人声与伴奏
        ffmpeg_cmd = f'ffmpeg -y -i "{instrumental_path}" -i "{vocal_path}" -filter_complex amix=inputs=2:duration=longest "{output_path}"'
        logger.info(f"执行命令: {ffmpeg_cmd}")
        ret_code = os.system(ffmpeg_cmd)

        if ret_code != 0 or not os.path.exists(output_path):
            logger.error("ffmpeg 执行失败或输出文件未生成")
            raise HTTPException(status_code=500, detail="ffmpeg 合并音频失败")

        # 编码为 URL 安全路径
        encoded_path = quote(output_path)
        encoded_name = quote(os.path.basename(output_path))

        logger.info(f"音频合并成功，保存路径: {output_path}")

        return {
            "merged_path": output_path,
            "download_url": f"/download_file?path={encoded_path}&name={encoded_name}",
            "play_url": f"/download_file?path={encoded_path}&name={encoded_name}&play=true"
        }

    except Exception as e:
        logger.exception(f"合并音频出错: {str(e)}")
        return JSONResponse(status_code=500, content={"error": f"合并音频失败: {str(e)}"})



if __name__ == "__main__":
    os.environ["weight_uvr5_root"] = os.path.join(RVC_ROOT, "assets", "uvr5_weights")

    print(f"模型目录: {WEIGHT_ROOT}")
    print(f"索引目录: {INDEX_ROOT}")
    print(f"额外索引目录: {OUTSIDE_INDEX_ROOT}")
    print(f"UVR5 模型目录: {os.environ['weight_uvr5_root']}")

    uvicorn.run(app, host="0.0.0.0", port=9527, log_level="debug")