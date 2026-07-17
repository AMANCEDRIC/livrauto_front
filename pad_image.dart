import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/images/logo_livre_auto.png');
  final image = img.decodeImage(file.readAsBytesSync());
  
  if (image != null) {
    // Android 12 splash screen logo should fit inside a circle of 192dp.
    // The total canvas is 288x288, but let's make a generous square canvas 
    // so the logo becomes small enough to not be cut.
    final targetSize = (image.width > image.height ? image.width : image.height) * 2;
    
    // Create a transparent image of targetSize x targetSize
    final paddedImage = img.Image(width: targetSize, height: targetSize);
    img.fill(paddedImage, color: img.ColorRgba8(255, 255, 255, 0)); // Transparent
    
    // Calculate the position to center the original image
    final x = (targetSize - image.width) ~/ 2;
    final y = (targetSize - image.height) ~/ 2;
    
    // Draw the original image onto the padded image
    img.compositeImage(paddedImage, image, dstX: x, dstY: y);
    
    // Save the padded image
    File('assets/images/logo_padded.png').writeAsBytesSync(img.encodePng(paddedImage));
    print('Padded image saved to assets/images/logo_padded.png');
  } else {
    print('Failed to load image');
  }
}
