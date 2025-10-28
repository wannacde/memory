
# Tài liệu chi tiết dự án Memory Card Game

Đây là tài liệu mô tả chức năng của các file mã nguồn quan trọng trong dự án, cùng với các package được sử dụng.

---

## 1. `pubspec.yaml`

### Chức năng
Đây là file cấu hình trung tâm của dự án Flutter. Nó định nghĩa các thông tin cơ bản của ứng dụng (tên, phiên bản, mô tả), phiên bản SDK, và quan trọng nhất là **quản lý tất cả các package phụ thuộc** mà dự án cần để hoạt động. Nó cũng là nơi khai báo các tài nguyên (assets) như hình ảnh, fonts, và trong trường hợp này là các file âm thanh.

### Các Dependencies chính
- **`provider`**: Dùng để quản lý trạng thái (State Management) một cách hiệu quả, giúp tách biệt logic nghiệp vụ khỏi giao diện người dùng.
- **`hive` / `hive_flutter`**: Một cơ sở dữ liệu NoSQL nhẹ và nhanh, được dùng để lưu trữ dữ liệu cục bộ trên thiết bị (ví dụ: thông tin người dùng, cài đặt).
- **`just_audio`**: Một thư viện mạnh mẽ để chơi các file âm thanh, hỗ trợ nhiều tính năng nâng cao và chạy nền.
- **`go_router`**: Dùng để quản lý điều hướng (navigation) trong ứng dụng, cho phép tạo các đường dẫn URL-based và xử lý các kịch bản điều hướng phức tạp.
- **`flutter_animate`**: Cung cấp các hiệu ứng hoạt ảnh (animation) một cách dễ dàng và linh hoạt.
- **`google_fonts`**: Cho phép sử dụng hàng ngàn font chữ từ Google Fonts một cách tiện lợi.

---

## 2. `lib/main.dart`

### Chức năng
Đây là **điểm khởi đầu (entry point)** của toàn bộ ứng dụng. Hàm `main()` sẽ được thực thi đầu tiên.

- **Khởi tạo các dịch vụ nền**: Trước khi chạy ứng dụng, nó đảm bảo các thành phần cần thiết đã sẵn sàng. Dòng `WidgetsFlutterBinding.ensureInitialized()` là bắt buộc khi cần thực thi các tác vụ bất đồng bộ trước `runApp()`. Trong file này, nó gọi `HiveHelper.init()` để thiết lập cơ sở dữ liệu Hive.
- **Cung cấp State Management (Providers)**: Bọc toàn bộ ứng dụng bằng `MultiProvider`. Điều này cho phép các widget con trong cây widget có thể truy cập và lắng nghe sự thay đổi trạng thái từ `UserProvider` và `GameProvider`. Bất kỳ đâu trong ứng dụng, bạn cũng có thể lấy được thông tin người dùng hoặc trạng thái của ván game.
- **Cấu hình ứng dụng**: `MaterialApp` là widget gốc, nơi bạn cấu hình các thuộc tính chung cho toàn ứng dụng như chủ đề (theme), font chữ (thông qua `GoogleFonts`), và màn hình khởi đầu (`home`).

### Packages sử dụng
- `flutter/material.dart`: Cung cấp các widget và công cụ theo ngôn ngữ thiết kế Material Design.
- `provider/provider.dart`: Để sử dụng `MultiProvider` và `ChangeNotifierProvider`.
- `google_fonts/google_fonts.dart`: Để áp dụng font chữ `Nunito` cho toàn bộ ứng dụng.
- `utils/hive_helper.dart`: (File nội bộ) Để khởi tạo Hive.
- `providers/*.dart`: (File nội bộ) Để cung cấp các lớp quản lý trạng thái.

---

## 3. `lib/providers/game_provider.dart`

### Chức năng
Đây là **bộ não của màn chơi game**. Lớp `GameProvider` kế thừa từ `ChangeNotifier`, chịu trách nhiệm quản lý toàn bộ trạng thái và logic của một ván game.

- **Lưu trữ trạng thái**: Chứa tất cả dữ liệu của ván game hiện tại: danh sách các lá bài (`_cards`), người chơi (`_player1`, `_player2`), lượt của người chơi hiện tại (`_currentPlayer`), các lá bài đang được lật (`_flippedIndices`), và các cờ trạng thái (flags) như `_isChecking`, `_canFlip`, `_gameEnded`.
- **Khởi tạo game (`initializeGame`)**: Tạo ra một bộ bài mới bằng cách gọi `ZodiacData.generateDeck()`, reset điểm số và các trạng thái về giá trị ban đầu.
- **Xử lý logic lật bài (`flipCard`)**: Kiểm tra xem người chơi có được phép lật bài không, cập nhật trạng thái `isFlipped` của lá bài, và gọi `notifyListeners()` để thông báo cho UI cập nhật lại giao diện.
- **Kiểm tra kết quả (`checkMatch`)**: Logic cốt lõi nhất. Sau khi hai lá bài được lật, hàm này so sánh chúng.
    - Nếu **khớp**: Cập nhật trạng thái `isMatched` cho các lá bài, cộng điểm và năng lượng (`energy`) cho người chơi, kiểm tra điều kiện thắng.
    - Nếu **không khớp**: Úp hai lá bài lại.
- **Chuyển lượt (`switchTurn`)**: Đổi lượt chơi giữa hai người chơi.
- **Thông báo thay đổi**: Bất cứ khi nào một trạng thái quan trọng thay đổi (ví dụ: lật bài, có kết quả), nó sẽ gọi `notifyListeners()` để UI (cụ thể là `GameScreen`) tự động cập nhật lại.

### Packages sử dụng
- `flutter/foundation.dart`: Cung cấp `ChangeNotifier`.
- Các file model và data nội bộ (`models/*.dart`, `utils/zodiac_data.dart`).

---

## 4. `lib/screens/game_screen.dart`

### Chức năng
Đây là file xây dựng **giao diện người dùng (UI)** cho màn hình chơi game. Nó lắng nghe `GameProvider` và hiển thị trạng thái của ván game cho người dùng.

- **Lấy dữ liệu từ Provider**: Sử dụng `context.watch<GameProvider>()` để kết nối với `GameProvider`. Bất cứ khi nào `GameProvider` gọi `notifyListeners()`, widget này sẽ được build lại.
- **Hiển thị bàn chơi**: Dùng `GridView.builder` để vẽ một lưới các lá bài dựa trên danh sách `game.cards` từ provider. Mỗi lá bài là một widget riêng (có thể là `CardItem`).
- **Xử lý tương tác người dùng**: Khi người dùng nhấn vào một lá bài, `GestureDetector` sẽ gọi hàm `game.flipCard(index)`.
- **Hiển thị thông tin game**: Hiển thị điểm số, tên người chơi hiện tại, và các thông tin khác lấy từ `GameProvider`.
- **Điều phối luồng game**: Sau khi người dùng lật 2 lá, nó có thể sử dụng một `Future.delayed` để tạo độ trễ trước khi gọi `game.checkMatch()`, cho phép người dùng nhìn thấy lá bài thứ hai trước khi chúng được xử lý.

### Packages sử dụng
- `flutter/material.dart`: Để xây dựng UI.
- `provider/provider.dart`: Để kết nối và lắng nghe `GameProvider`.
- Các widget, provider, model nội bộ.

---

## 5. `lib/utils/audio_manager.dart`

### Chức năng
Đây là một lớp quản lý tập trung cho việc **phát âm thanh** trong toàn bộ ứng dụng.

- **Singleton Pattern**: Thường được thiết kế theo mẫu Singleton để chỉ có một thực thể duy nhất của `AudioManager` tồn tại, giúp quản lý tài nguyên (audio player) hiệu quả.
- **Trừu tượng hóa việc phát âm thanh**: Cung cấp các hàm đơn giản như `playFlipSound()`, `playMatchSound()`, `playBackgroundMusic()`. Các phần khác của ứng dụng chỉ cần gọi các hàm này mà không cần quan tâm đến việc triển khai chi tiết bên trong (sử dụng `just_audio`).
- **Quản lý Audio Player**: Khởi tạo, cấu hình, và giải phóng (`dispose`) các đối tượng `AudioPlayer` từ package `just_audio`. Nó có thể quản lý nhiều player cùng lúc, ví dụ một cho nhạc nền và một cho hiệu ứng âm thanh.
- **Kiểm soát âm lượng và trạng thái**: Có thể chứa logic để bật/tắt âm thanh, điều chỉnh âm lượng dựa trên cài đặt của người dùng.

### Packages sử dụng
- `just_audio/just_audio.dart`: Là thư viện cốt lõi để thực hiện việc phát âm thanh.

---

## 6. `lib/models/zodiac_card.dart`

### Chức năng
Đây là một **lớp mô hình dữ liệu (data model)**, định nghĩa cấu trúc của một đối tượng lá bài Cung Hoàng Đạo.

- **Định nghĩa thuộc tính**: Chứa các thuộc tính của một lá bài, ví dụ: `name` (tên cung hoàng đạo), `imagePath` (đường dẫn hình ảnh), `element` (nguyên tố), và quan trọng là các trạng thái trong game như `isFlipped` (đang lật hay úp) và `isMatched` (đã được ghép đôi thành công hay chưa).
- **Tính đóng gói**: Đóng gói tất cả dữ liệu liên quan đến một lá bài vào một đối tượng duy nhất, giúp mã nguồn trở nên sạch sẽ và dễ quản lý hơn. `GameProvider` sẽ làm việc với một danh sách các đối tượng `ZodiacCard`.

### Packages sử dụng
- Không có package bên ngoài. Đây là một lớp Dart thuần túy.
