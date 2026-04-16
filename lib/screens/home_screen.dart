import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../widgets/news_item.dart';
import 'favorite_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => Provider.of<NewsProvider>(context, listen: false).fetchNews());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tin Tức Mới', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoriteScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFFFDF7FF),
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF9575CD), Color(0xFFB39DDB)],
                ),
              ),
              child: Container(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 40, color: Color(0xFF9575CD)),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Đoàn Thị Ngọc Ánh',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'MSV: 20223240',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            _buildDrawerItem(Icons.home_rounded, 'Trang chủ', () => Navigator.pop(context)),
            _buildDrawerItem(Icons.favorite_rounded, 'Yêu thích', () {
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoriteScreen()));
            }),
            _buildDrawerItem(Icons.settings_rounded, 'Cài đặt', () {
              Navigator.pop(context);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
            const Spacer(),
            _buildDrawerItem(Icons.info_outline_rounded, 'Thông tin ứng dụng', () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'News App',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.newspaper, color: Color(0xFF9575CD), size: 40),
                children: const [
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text('Đồ án môn học: Lập trình di động'),
                  ),
                  Text('Sinh viên thực hiện: Đoàn Thị Ngọc Ánh'),
                  Text('Mã sinh viên: 20223240'),
                  Text('Lớp: DCCNTT 13.10.17'),
                ],
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            decoration: const BoxDecoration(
              color: Color(0xFF9575CD),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm tiêu đề tin tức...',
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white70),
                  onPressed: () {
                    _searchController.clear();
                    Provider.of<NewsProvider>(context, listen: false).searchNews('');
                  },
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                Provider.of<NewsProvider>(context, listen: false).searchNews(value);
              },
            ),
          ),
          Expanded(
            child: Consumer<NewsProvider>(
              builder: (ctx, newsProvider, child) {
                if (newsProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF9575CD)));
                }

                if (newsProvider.errorMessage.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, size: 80, color: Colors.orangeAccent),
                          const SizedBox(height: 16),
                          Text(
                            newsProvider.errorMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => newsProvider.fetchNews(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Tải lại trang'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9575CD),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (newsProvider.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 80, color: Colors.purple.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        const Text('Không tìm thấy tin tức phù hợp', style: TextStyle(color: Colors.grey, fontSize: 16)),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: const Color(0xFF9575CD),
                  onRefresh: () => newsProvider.fetchNews(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 12, bottom: 20),
                    itemCount: newsProvider.items.length,
                    itemBuilder: (ctx, i) => NewsItem(news: newsProvider.items[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF7E57C2)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        hoverColor: const Color(0xFFF3E5F5),
      ),
    );
  }
}
