import 'dart:convert';
import 'dart:io';

// 1. Tạo lớp Order
class Order {
  String item;
  String itemName;
  double price;
  String currency;
  int quantity;

  Order({
    required this.item,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });

  // Hàm khởi tạo từ JSON (Factory Constructor)
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      item: json['Item'] ?? '',
      itemName: json['ItemName'] ?? '',
      price: (json['Price'] as num).toDouble(),
      currency: json['Currency'] ?? '',
      quantity: json['Quantity'] ?? 0,
    );
  }

  // Chuyển đối tượng thành Map để lưu vào file JSON
  Map<String, dynamic> toJson() {
    return {
      'Item': item,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }

  @override
  String toString() {
    return '| ${item.padRight(7)} | ${itemName.padRight(15)} | ${price.toString().padRight(8)} | ${currency.padRight(5)} | ${quantity.toString().padRight(5)} |';
  }
}

void main() async {
  // Chuỗi JSON ban đầu
  String jsonString = '''
  [
    {"Item": "A1000","ItemName": "Iphone 15","Price": 1200,"Currency": "USD","Quantity": 1},
    {"Item": "A1001","ItemName": "Iphone 16","Price": 1500,"Currency": "USD","Quantity": 1}
  ]
  ''';

  // 2. Chuyển đổi JSON sang danh sách List<Order>
  List<dynamic> jsonData = jsonDecode(jsonString);
  List<Order> orders = jsonData.map((item) => Order.fromJson(item)).toList();

  print("--- DANH SÁCH ĐƠN HÀNG HIỆN TẠI ---");
  displayOrders(orders);

  // 3. Thêm đơn hàng mới từ bàn phím
  print("\n--- THÊM ĐƠN HÀNG MỚI ---");
  Order newOrder = inputOrder();
  orders.add(newOrder);

  // 4. Hiển thị lại danh sách sau khi thêm
  print("\n--- DANH SÁCH SAU KHI CẬP NHẬT ---");
  displayOrders(orders);

  // 5. Tìm kiếm đơn hàng
  print("\n--- TÌM KIẾM ĐƠN HÀNG ---");
  stdout.write("Nhập tên sản phẩm cần tìm: ");
  String? keyword = stdin.readLineSync();
  if (keyword != null && keyword.isNotEmpty) {
    searchOrders(orders, keyword);
  }

  // 6. Ghi vào file order.json (Nâng cao)
  saveToFile(orders);
}

// Hàm hiển thị danh sách đơn hàng
void displayOrders(List<Order> orders) {
  print("-" * 60);
  print("| Item    | Item Name       | Price    | Curr  | Qty   |");
  print("-" * 60);
  for (var order in orders) {
    print(order);
  }
  print("-" * 60);
}

// Hàm nhập thông tin từ bàn phím
Order inputOrder() {
  stdout.write("Nhập mã Item: ");
  String item = stdin.readLineSync() ?? "";
  
  stdout.write("Nhập tên sản phẩm: ");
  String itemName = stdin.readLineSync() ?? "";
  
  stdout.write("Nhập giá: ");
  double price = double.tryParse(stdin.readLineSync() ?? "0") ?? 0.0;
  
  stdout.write("Nhập tiền tệ (VD: USD): ");
  String currency = stdin.readLineSync() ?? "USD";
  
  stdout.write("Nhập số lượng: ");
  int quantity = int.tryParse(stdin.readLineSync() ?? "0") ?? 0;

  return Order(
    item: item,
    itemName: itemName,
    price: price,
    currency: currency,
    quantity: quantity,
  );
}

// Hàm tìm kiếm theo tên
void searchOrders(List<Order> orders, String keyword) {
  var results = orders.where((o) => o.itemName.toLowerCase().contains(keyword.toLowerCase())).toList();
  
  if (results.isEmpty) {
    print("Không tìm thấy sản phẩm nào chứa từ khóa: '$keyword'");
  } else {
    print("Kết quả tìm kiếm cho '$keyword':");
    displayOrders(results);
  }
}

// Hàm lưu vào file JSON
void saveToFile(List<Order> orders) {
  try {
    final file = File('order.json');
    // Chuyển List<Order> thành List<Map> rồi mới encode sang String
    String jsonOutput = jsonEncode(orders.map((o) => o.toJson()).toList());
    file.writeAsStringSync(jsonOutput);
    print("\n[Thành công] Toàn bộ dữ liệu đã được lưu vào file order.json");
  } catch (e) {
    print("\n[Lỗi] Không thể ghi file: $e");
  }
}