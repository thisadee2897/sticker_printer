# Sticker Printer App 🖨️

แอปพิมพ์สติ๊กเกอร์ผ่าน Bluetooth สำหรับเครื่องพิมพ์ที่รองรับ TSPL

## คุณสมบัติ ✨

- 🔵 **เชื่อมต่อ Bluetooth Classic** - ไม่ใช่ BLE (รองรับ flutter_bluetooth_serial)
- 📡 **สแกนหาอุปกรณ์** - ค้นหาและเชื่อมต่อเครื่องพิมพ์
- 🎨 **ตัวอย่างสติ๊กเกอร์** - แสดงตัวอย่างก่อนพิมพ์
- 📦 **ข้อมูลสินค้า** - ชื่อสินค้า, น้ำหนัก, บาร์โค้ด
- 🏷️ **ขนาดสติ๊กเกอร์** - 60mm x 40mm
- 📝 **TSPL Commands** - ส่งคำสั่งพิมพ์แบบ TSPL ที่ถูกต้อง

## เทคโนโลยี 🛠️

- **Flutter** - Framework
- **Riverpod** - State Management
- **flutter_bluetooth_serial** - Bluetooth Classic
- **barcode_widget** - แสดงบาร์โค้ด
- **permission_handler** - จัดการ Permissions

## ตัวอย่างข้อมูล 📋

```dart
ชื่อสินค้า: ปลา
น้ำหนัก: 1.25 kg
บาร์โค้ด: 1234567890
```

## โครงสร้างโปรเจค 📁

```
lib/
├── main.dart                      # Entry point
├── models/
│   └── sticker_data.dart         # Model ข้อมูลสติ๊กเกอร์
├── providers/
│   └── bluetooth_provider.dart   # Bluetooth state management
├── screens/
│   ├── bluetooth_screen.dart     # หน้าสแกนและเชื่อมต่อ
│   └── printer_screen.dart       # หน้าพิมพ์และแสดงตัวอย่าง
└── utils/
    └── tspl_commands.dart        # TSPL command generator
```

## Permissions (Android) 🔐

แอปนี้มี permissions ที่จำเป็นสำหรับ Bluetooth ใน `AndroidManifest.xml`:

### Android 12+
```xml
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
```

### Android 11-
```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

## วิธีใช้งาน 🚀

### 1. ติดตั้ง Dependencies
```bash
flutter pub get
```

### 2. รันแอป
```bash
flutter run
```

### 3. ขั้นตอนการใช้งาน

1. **เปิดแอป** - จะเข้าสู่หน้า Bluetooth Screen
2. **เปิด Bluetooth** - ตรวจสอบว่าเปิด Bluetooth บนมือถือแล้ว
3. **กดค้นหาอุปกรณ์** - สแกนหาเครื่องพิมพ์
4. **เชื่อมต่อ** - เลือกเครื่องพิมพ์และกดเชื่อมต่อ
5. **ไปหน้าพิมพ์** - กดไอคอน print ที่ AppBar
6. **กรอกข้อมูล** - ชื่อสินค้า, น้ำหนัก, บาร์โค้ด
7. **ตรวจสอบตัวอย่าง** - ดูตัวอย่างสติ๊กเกอร์
8. **พิมพ์** - กดปุ่ม "พิมพ์สติ๊กเกอร์"

## TSPL Commands 📝

แอปใช้ TSPL (TSC Printer Language) ในการสั่งพิมพ์:

- `SIZE` - กำหนดขนาดกระดาษ
- `GAP` - กำหนดช่องว่างระหว่างฉลาก
- `DENSITY` - ความเข้มหมึก (0-15)
- `SPEED` - ความเร็วในการพิมพ์ (1-5)
- `TEXT` - พิมพ์ข้อความ
- `BARCODE` - พิมพ์บาร์โค้ด
- `PRINT` - สั่งพิมพ์

### ตัวอย่าง TSPL Command
```
SIZE 480 mm,320 mm
GAP 2 mm,0 mm
DIRECTION 0,0
DENSITY 10
SPEED 3
CLS
TEXT 10,10,"TSS24.BF2",0,1,1,"ชื่อสินค้า:"
TEXT 10,45,"TSS24.BF2",0,2,2,"ปลา"
BARCODE 10,200,"128",80,1,0,2,4,"1234567890"
PRINT 1,1
```

## หน้าจอต่างๆ 📱

### Bluetooth Screen
- แสดงสถานะการเชื่อมต่อ
- สแกนหาอุปกรณ์ Bluetooth
- รายการอุปกรณ์ที่พบ
- เชื่อมต่อ/ตัดการเชื่อมต่อ

### Printer Screen
- ฟอร์มกรอกข้อมูลสินค้า
- ตัวอย่างสติ๊กเกอร์แบบเรียลไทม์
- ปุ่มพิมพ์สติ๊กเกอร์
- ปุ่มพิมพ์ทดสอบ

## การปรับแต่ง 🎨

### เปลี่ยนขนาดกระดาษ
แก้ไขใน `lib/utils/tspl_commands.dart`:
```dart
static const int paperWidthMM = 60;  // ความกว้าง (mm)
static const int paperHeightMM = 40; // ความสูง (mm)
```

### เปลี่ยนข้อมูลตัวอย่าง
แก้ไขใน `lib/screens/printer_screen.dart`:
```dart
final stickerDataProvider = StateProvider<StickerData>(
  (ref) => StickerData(
    productName: 'ชื่อสินค้าของคุณ',
    weight: 1.50,
    barcode: '9876543210',
  ),
);
```

## ปัญหาที่พบบ่อย 🔧

### ไม่สามารถสแกนหาอุปกรณ์ได้
- ตรวจสอบว่าเปิด Bluetooth แล้ว
- ตรวจสอบ Permissions
- ลอง Grant permissions ด้วยตนเองในการตั้งค่า

### ไม่สามารถเชื่อมต่อได้
- ตรวจสอบว่าเครื่องพิมพ์เปิดอยู่
- ลองจับคู่อุปกรณ์ในการตั้งค่า Bluetooth ก่อน
- ปิดแอปอื่นที่อาจใช้ Bluetooth อยู่

### พิมพ์ไม่ออก
- ตรวจสอบการเชื่อมต่อ
- ตรวจสอบว่าเครื่องพิมพ์รองรับ TSPL
- ลองพิมพ์ทดสอบก่อน (ไอคอน science)
- ตรวจสอบกระดาษและหมึก

## License 📄

MIT License

---

พัฒนาด้วย ❤️ โดย GitHub Copilot
