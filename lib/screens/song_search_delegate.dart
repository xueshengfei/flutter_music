import 'package:flutter/material.dart';

class SongSearchDelegate extends SearchDelegate {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return const Center(child: Text('搜索结果 - 待实现'));
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('输入歌曲名或歌手名'));
  }
}