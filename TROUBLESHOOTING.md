# วิธีแก้ปัญหาเครื่องพิมพ์ไม่ตอบสนอง

## สิ่งที่แก้ไข ✅

### 1. แก้ไข TSPL Commands Line Endings
- เปลี่ยนจาก `writeln()` เป็น `write()` พร้อม `\r\n`
- เครื่องพิมพ์ TSPL ต้องการ CR+LF (`\r\n`) ในทุกบรรทัด

### 2. เพิ่ม Debug Logging ใน Kotlin
```kotlin
android.util.Log.d("Bluetooth", "Sending data (${data.length} bytes)")
android.util.Log.d("Bluetooth", "Data sent successfully")
```

### 3. เพิ่ม Error Handling
- ตรวจสอบ connection status ก่อนส่งข้อมูล
- แสดง error message ที่ชัดเจน
- เพิ่ม delay 100ms หลังส่งข้อมูล

### 4. เพิ่ม Print Debug ใน Dart
```dart
print('=== TSPL Commands ===');
print(tsplCommands);
```

## วิธีตรวจสอบปัญหา 🔍

### 1. ดู Logcat (Android Studio)
```bash
# หรือใช้ command line
adb logcat | grep Bluetooth
```

จะเห็น logs:
```
D/Bluetooth: Connecting to device: XX:XX:XX:XX:XX:XX
D/Bluetooth: Device found: Printer Name
D/Bluetooth: Socket created, connecting...
D/Bluetooth: Connected successfully!
D/Bluetooth: Sending data (XXX bytes)
D/Bluetooth: Data sent successfully
```

### 2. ดู Flutter Console
จะเห็น TSPL commands ที่ส่งไป:
```
=== TSPL Commands ===
SIZE 480 mm,320 mm
GAP 2 mm,0 mm
...
PRINT 1,1
=== End Commands ===
```

### 3. ตรวจสอบ Connection
- ดูว่ามีการ์ด "เชื่อมต่อแล้ว" ปรากฏหรือไม่
- ไฟ LED บน Bluetooth adapter ของเครื่องพิมพ์ควรเปลี่ยนสี

## ขั้นตอนการทดสอบ 🧪

### 1. ทดสอบพิมพ์แบบง่าย
1. เชื่อมต่อเครื่องพิมพ์
2. กดปุ่มพิมพ์ทดสอบ (ไอคอน science)
3. ดู logs ว่าข้อมูลถูกส่งหรือไม่

### 2. ทดสอบพิมพ์สติ๊กเกอร์
1. กรอกข้อมูล
2. กดพิมพ์สติ๊กเกอร์
3. ดู logs และตรวจสอบว่าเครื่องพิมพ์ทำงานหรือไม่

## ปัญหาที่อาจพบและวิธีแก้ 🔧

### ❌ ส่งข้อมูลสำเร็จแต่เครื่องพิมพ์ไม่พิมพ์

**สาเหตุ:**
1. **TSPL Commands ไม่ถูกต้อง**
   - ตรวจสอบ syntax ใน logs
   - ลองปรับค่า DENSITY, SPEED

2. **ขนาดกระดาษไม่ตรง**
   - เปลี่ยนค่าใน `tspl_commands.dart`:
   ```dart
   static const int paperWidthMM = 60;  // ปรับตามเครื่องพิมพ์
   static const int paperHeightMM = 40;
   ```

3. **Font ไม่รองรับภาษาไทย**
   - ลองใช้ font อื่น เช่น "3", "4", "5"
   - หรือใช้ QRCODE แทน TEXT สำหรับภาษาไทย

### ❌ ขึ้น "NOT_CONNECTED"

**วิธีแก้:**
1. ตรวจสอบว่าเชื่อมต่อจริงหรือไม่
2. ลองเชื่อมต่อใหม่
3. ตรวจสอบว่า Bluetooth ยังเปิดอยู่

### ❌ ขึ้น "SEND_FAILED"

**วิธีแก้:**
1. Connection หลุด - เชื่อมต่อใหม่
2. Buffer เต็ม - รอสักครู่แล้วส่งใหม่
3. เครื่องพิมพ์ปิด - เปิดเครื่องพิมพ์

## คำสั่ง TSPL ที่ควรรู้ 📝

### คำสั่งพื้นฐาน
```tspl
SIZE 480 mm,320 mm        # ขนาดกระดาษ
GAP 2 mm,0 mm            # ช่องว่างระหว่างฉลาก
DIRECTION 0,0            # ทิศทางการพิมพ์
DENSITY 10               # ความเข้มหมึก (0-15)
SPEED 3                  # ความเร็ว (1-5)
CLS                      # ล้างบัฟเฟอร์
TEXT x,y,"font",rot,x_mul,y_mul,"text"  # พิมพ์ข้อความ
BARCODE x,y,"type",height,readable,rot,narrow,wide,"data"  # พิมพ์บาร์โค้ด
PRINT copies,copies      # สั่งพิมพ์
```

### ตัวอย่างคำสั่งทดสอบง่ายๆ
```tspl
SIZE 60 mm,40 mm
CLS
TEXT 10,10,"3",0,2,2,"Hello"
PRINT 1,1
```

## เคล็ดลับการใช้งาน 💡

1. **ทดสอบพิมพ์ก่อนเสมอ** - กดปุ่มทดสอบก่อนพิมพ์สติ๊กเกอร์จริง
2. **ดู Logs** - เปิด Logcat หรือ Flutter console เพื่อดูปัญหา
3. **เชื่อมต่อใหม่** - ถ้ามีปัญหาลองตัดและเชื่อมต่อใหม่
4. **อ่านคู่มือเครื่องพิมพ์** - ตรวจสอบ TSPL commands ที่เครื่องรองรับ
5. **ปรับค่า DENSITY และ SPEED** - ถ้าพิมพ์ไม่ชัดหรือช้าเกินไป

## ตัวอย่าง TSPL Command ที่ส่งไปจริง

```tspl
SIZE 480 mm,320 mm
GAP 2 mm,0 mm
DIRECTION 0,0
DENSITY 10
SPEED 3
CLS
TEXT 10,10,"TSS24.BF2",0,1,1,"ชื่อสินค้า:"
TEXT 10,45,"TSS24.BF2",0,2,2,"ปลา"
TEXT 10,100,"TSS24.BF2",0,1,1,"น้ำหนัก:"
TEXT 10,135,"TSS24.BF2",0,2,2,"1.25 kg"
BARCODE 10,200,"128",80,1,0,2,4,"1234567890"
PRINT 1,1
```

## การดู Logs แบบละเอียด

### ใน VS Code Terminal
```bash
flutter run -v
```

### ใน Android Studio
1. เปิด Logcat
2. Filter: `Bluetooth`
3. ดู logs ทุกครั้งที่กดพิมพ์

### ใน Command Line
```bash
# Terminal 1: Run app
flutter run

# Terminal 2: Watch logs
adb logcat -s Bluetooth:D Flutter:D
```

---

**หมายเหตุ:** ถ้าเครื่องพิมพ์ยังไม่ตอบสนอง ให้:
1. ตรวจสอบว่าเครื่องพิมพ์รองรับ TSPL
2. ลองส่งคำสั่งง่ายๆ ก่อน (ใช้ปุ่มทดสอบ)
3. ดู logs เพื่อหาสาเหตุ
4. ตรวจสอบคู่มือเครื่องพิมพ์
