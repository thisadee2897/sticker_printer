import '../models/sticker_data.dart';
import 'dart:typed_data';

class ESCPOSCommands {
  // ขนาดสติ๊กเกอร์ 60mm x 40mm
  static const double widthMM = 60;
  static const double heightMM = 40;
  
  // ESC/POS Control Characters
  static const int ESC = 0x1B;  // Escape
  static const int GS = 0x1D;   // Group Separator
  static const int LF = 0x0A;   // Line Feed
  static const int FF = 0x0C;   // Form Feed
  static const int CR = 0x0D;   // Carriage Return

  /// Initialize printer
  static String initializePrinter() {
    return String.fromCharCodes([ESC, 0x40]); // ESC @
  }

  /// Feed paper by n lines
  static String feedLines(int lines) {
    return String.fromCharCodes([ESC, 0x64, lines]); // ESC d n
  }

  /// Feed paper (Form Feed)
  static String formFeed() {
    return String.fromCharCodes([FF]); // Form Feed
  }

  /// Cut paper (if supported)
  static String cutPaper() {
    return String.fromCharCodes([GS, 0x56, 0x00]); // GS V 0
  }

  /// Set text alignment (0=left, 1=center, 2=right)
  static String setAlignment(int align) {
    return String.fromCharCodes([ESC, 0x61, align]); // ESC a n
  }

  /// Set text size (0-7 for width and height)
  static String setTextSize(int width, int height) {
    int size = (width << 4) | height;
    return String.fromCharCodes([GS, 0x21, size]); // GS ! n
  }

  /// Set bold text
  static String setBold(bool enable) {
    return String.fromCharCodes([ESC, 0x45, enable ? 1 : 0]); // ESC E n
  }

  /// Set underline
  static String setUnderline(bool enable) {
    return String.fromCharCodes([ESC, 0x2D, enable ? 1 : 0]); // ESC - n
  }

  /// Print text and line feed
  static String printLine(String text) {
    return '$text\n';
  }

  /// Generate commands for printing a product sticker
  static String generateStickerCommands(StickerData data) {
    StringBuffer commands = StringBuffer();

    // Initialize printer
    commands.write(initializePrinter());
    
    // Try simple text printing
    commands.write('=== PRODUCT LABEL ===\n');
    commands.write('\n');
    
    // Product name
    commands.write('Name: ${data.productName}\n');
    commands.write('\n');
    
    // Weight
    commands.write('Weight: ${data.weight.toStringAsFixed(2)} kg\n');
    commands.write('\n');
    
    // Barcode number
    commands.write('Barcode: ${data.barcode}\n');
    commands.write('\n');
    
    // Feed paper to tear position
    commands.write(feedLines(5));

    return commands.toString();
  }

  /// Generate test print command
  static String generateTestPrint() {
    StringBuffer commands = StringBuffer();

    // Initialize printer first
    commands.write(initializePrinter());
    
    // Try very simple text - just ASCII characters
    commands.write('TEST PRINT\n');
    commands.write('Hello World\n');
    commands.write('123456789\n');
    
    // Feed lines
    commands.write(feedLines(5));

    return commands.toString();
  }

  /// Simple feed test
  static String generateFeedTest() {
    StringBuffer commands = StringBuffer();
    
    // Initialize
    commands.write(initializePrinter());
    
    // Print line
    commands.write(printLine('Feed Test'));
    
    // Feed 5 lines
    commands.write(feedLines(5));
    
    return commands.toString();
  }

  /// Minimal test - just feed
  static String generateMinimalTest() {
    return feedLines(5); // Just feed 5 lines
  }
}
