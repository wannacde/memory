import 'package:flutter/material.dart';
import '../utils/audio_manager.dart';

class HowToPlayScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hướng Dẫn Chơi'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            AudioManager.playButtonPress();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple[100]!, Colors.pink[100]!],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(
                '🎯 Mục Tiêu',
                'Đấu với đối thủ bằng 12 chiến binh Hoàng Đạo với kỹ năng độc đáo! và dánh chiến thắng bằng số điểm cao nhất',
              ),
              _buildSection(
                '🎮 Cách Chơi',
                '1. Luân phiên lật 2 thẻ bài\n2. Ghép cặp để thu thập thẻ Hoàng Đạo\n3. Thu thập 2+ thẻ cùng loại để mở khóa kỹ năng\n4. Sử dụng năng lượng để kích hoạt khả năng mạnh\n5. Điểm cao nhất thắng!',
              ),
              _buildSection(
                '⚡ Hệ Thống Năng Lượng',
                'Ghép đúng: +1 Năng lượng\nGhép sai: +0.2 Năng lượng',
              ),
              _buildSection(
                '🌍 Hệ Thống Ngũ Hành',
                'Thủy: Chuột, Heo 🐭🐷\nMộc: Hổ, Thỏ 🐅🐰\nHỏa: Rắn, Ngựa 🐍🐎\nThổ: Trâu, Rồng, Dê, Chó 🐂🐉🐐🐕\nKim: Khỉ, Gà 🐵🐓\n\nKích hoạt: Cần 2 cặp cùng nguyên tố (có thể khác con giáp)\nVí dụ: Trâu+Trâu và Rồng+Rồng = Kích hoạt Thổ\nTương khắc: Thủy>Hỏa>Kim>Mộc>Thổ>Thủy',
              ),
              _buildSection(
                '🎲 Sự Kiện Ngẫu Nhiên (Mỗi 5 lượt)',
                '☄️ Mưa Thiên Thạch: Xáo trộn thẻ chưa ghép\n⚡ Bùng Nổ Năng Lượng: +2 năng lượng cho cả hai\n🧠 Tia Chớp Trí Nhớ: Hiện tất cả thẻ trong 2 giây\n🌟 Phước Lành Hoàng Đạo: Lần ghép tiếp theo x2 điểm',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          SizedBox(height: 10),
          Text(content, style: TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
