class ApiConstants {
  // 使用 static const 声明常量
  static const String appName = 'MyMusicApp';
  static const String Token = "fbb73e1ab5d8450f843f67112cb3240a";
//  static  const String baseIPV4= "localhost";
  static  const String baseIPV4= "192.168.0.14";
//  static  const String localhost= "localhost";
  static const String RVC_POST ="9527";
  static  const String  JELLYFIN_BASE_URL= "http://" + ApiConstants.baseIPV4 + ":8096";
  static  const String  RVC_URL= "http://" + ApiConstants.baseIPV4 + ":" +ApiConstants.RVC_POST;
  static  const String  JELLYFIN_API_KEY  = "fbb73e1ab5d8450f843f67112cb3240a";
  static  const  String  userId = "19d9252be27443bb9aa6ec15d40b40e0";
  static const String baseUrl = JELLYFIN_BASE_URL +'/Users/' +userId;

    //  flutter run -d edge --web-port=8080 运行在8080端口，通过nginx转发 8096 ,运行前确保nginx已经运行

  // 私有构造函数，防止实例化
  ApiConstants._();

}