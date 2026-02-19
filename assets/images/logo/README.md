# **logo\_assets** 

This document provides guidance for developers and designers on the correct usage and implementation of the project's visual identity assets.

---

## **Logo Inventory**

| File Name | Format | Description |
| :---- | :---- | :---- |
| logo.png | Raster | Primary logo with transparent background (512x512). |
| logo.svg | Vector | Scalable primary logo for web and high-resolution printing. |
| logo\_1.png | Raster | Secondary logo variant with a solid background (512x512). |
| logo\_1.svg | Vector | Scalable secondary logo variant with a solid background. |

---

## **Visual Reference**

### **Usage Scenarios**

Plaintext

```
Transparent Background (logo)
Used for: 
- Game UI (In-game overlays)
- Website headers
- Watermarks

With Background (logo_1)
Used for: 
- Profile pictures (Social Media)
- App Store / Play Market icons
- Marketing banners
```

---

## **Technical Specifications**

* **Dimensions:** Raster files (.png) are authored at **512 x 512 px**.  
* **Scalability:** Vector files (.svg) should be used for any implementation requiring sizes larger than 512px to avoid pixelation.  
* **Color Space:** RGB (optimized for digital screens).

---

## **Implementation Notes**

1. **Transparency:** When using logo.png, ensure the engine/renderer supports Alpha blending to preserve the transparent background.  
2. **Padding:** Maintain a "Clear Space" (safe zone) around the logo of at least 10% of its width to ensure visibility and brand integrity.  
3. **Consistency:** Do not stretch or distort the logos; always maintain a **1:1 aspect ratio**.

Last updated: February 2026