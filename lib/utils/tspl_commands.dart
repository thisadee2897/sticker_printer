import '../models/sticker_data.dart';

class TSPLCommands {
  // Paper size: 60mm x 40mm
  static const int paperWidthMM = 60;
  static const int paperHeightMM = 40;
  
  // Convert mm to dots (203 DPI printer)
  static const double dotsPerMM = 8.0; // 203 DPI ≈ 8 dots/mm
  static final int paperWidthDots = (paperWidthMM * dotsPerMM).round();
  static final int paperHeightDots = (paperHeightMM * dotsPerMM).round();

  /// Generate TSPL commands for printing a product sticker
  static String generateStickerCommands(StickerData data) {
    StringBuffer commands = StringBuffer();

    // Set codepage for UTF-8 support
    commands.write('CODEPAGE UTF-8\r\n');
    
    // Set paper size in dots
    commands.write('SIZE 480,320\r\n');
    
    // Set gap between labels (in dots)
    commands.write('GAP 16,0\r\n');
    
    // Set print direction
    commands.write('DIRECTION 0\r\n');
    
    // Set density and speed
    commands.write('DENSITY 8\r\n');
    commands.write('SPEED 4\r\n');
    
    // Set sensor type
    commands.write('SET TEAR ON\r\n');
    
    // Clear buffer
    commands.write('CLS\r\n');

    // --- Content Layout ---
    
    // Name label
    commands.write('TEXT 10,10,"3",0,1,1,"Name:"\r\n');
    
    // Product Name
    commands.write('TEXT 10,35,"4",0,1,1,"${data.productName}"\r\n');
    
    // Weight label
    commands.write('TEXT 10,70,"3",0,1,1,"Weight:"\r\n');
    
    // Weight value
    commands.write('TEXT 10,95,"4",0,1,1,"${data.weight.toStringAsFixed(2)} kg"\r\n');
    
    // Barcode
    commands.write('BARCODE 10,140,"128",60,1,0,2,2,"${data.barcode}"\r\n');

    // Print command
    commands.write('PRINT 1,1\r\n');
    
    return commands.toString();
  }

  /// Generate TSPL commands with custom layout
  static String generateCustomSticker({
    required String productName,
    required double weight,
    required String barcode,
    int copies = 1,
  }) {
    StringBuffer commands = StringBuffer();

    commands.write('SIZE $paperWidthDots,$paperHeightDots\r\n');
    commands.write('GAP 16,0\r\n');
    commands.write('DIRECTION 0\r\n');
    commands.write('DENSITY 8\r\n');
    commands.write('SPEED 4\r\n');
    commands.write('CLS\r\n');

    // Draw border (optional)
    commands.write('BOX 5,5,${paperWidthDots - 5},${paperHeightDots - 5},2\r\n');
    
    // Content with border
    commands.write('TEXT 15,15,"3",0,1,1,"Name:"\r\n');
    commands.write('TEXT 15,40,"4",0,1,1,"$productName"\r\n');
    
    commands.write('TEXT 15,75,"3",0,1,1,"Weight:"\r\n');
    commands.write('TEXT 15,100,"4",0,1,1,"${weight.toStringAsFixed(2)} kg"\r\n');
    
    commands.write('BARCODE 15,150,"128",60,1,0,2,2,"$barcode"\r\n');

    commands.write('PRINT $copies,1\r\n');
    
    return commands.toString();
  }

  /// Test print command
  static String generateTestPrint() {
    StringBuffer commands = StringBuffer();

    // Very minimal test
    commands.write('SIZE 480,320\r\n');
    commands.write('GAP 16,0\r\n');
    commands.write('DIRECTION 0\r\n');
    commands.write('SET TEAR ON\r\n');
    commands.write('CLS\r\n');
    
    // Simple text only
    commands.write('TEXT 100,100,"5",0,2,2,"TEST"\r\n');
    
    // Print immediately
    commands.write('PRINT 1,1\r\n');
    
    return commands.toString();
  }

  /// Get printer status
  static String getStatus() {
    return '<ESC>!?\r\n';
  }

  /// Feed paper - ส่งคำสั่งให้เครื่องดันกระดาษออกมา
  static String feedPaper(int dots) {
    return 'FORMFEED\r\n';
  }
  
  /// Initialize printer - รีเซ็ตเครื่องพิมพ์
  static String initializePrinter() {
    StringBuffer commands = StringBuffer();
    commands.write('SIZE 480,320\r\n');
    commands.write('GAP 16,0\r\n');
    commands.write('DIRECTION 0\r\n');
    commands.write('SET TEAR ON\r\n');
    commands.write('SET CUTTER OFF\r\n');
    return commands.toString();
  }
  
  /// Very simple test - แค่ข้อความเดียว
  static String generateMinimalTest() {
    return 'SIZE 480,320\r\nCLS\r\nTEXT 100,100,"5",0,2,2,"OK"\r\nPRINT 1,1\r\n';
  }
}
