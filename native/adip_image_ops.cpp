#include <cstddef>
#include <cstdint>

#if defined(_WIN32)
#define ADIP_EXPORT __declspec(dllexport)
#else
#define ADIP_EXPORT __attribute__((visibility("default")))
#endif

extern "C" {

/**
 * Fixed-point bilinear RGBA downscaler for large camera/gallery photos.
 * Uses 16.16 fixed-point coordinates to avoid per-pixel floating-point casts.
 */
ADIP_EXPORT void resize_rgba_bilinear_fast(
    const uint8_t* src,
    int32_t src_w,
    int32_t src_h,
    uint8_t* dst,
    int32_t dst_w,
    int32_t dst_h) {
  if (!src || !dst || src_w <= 0 || src_h <= 0 || dst_w <= 0 || dst_h <= 0) {
    return;
  }

  const int32_t scale_x =
      (dst_w > 1) ? (((src_w - 1) << 16) / (dst_w - 1)) : 0;
  const int32_t scale_y =
      (dst_h > 1) ? (((src_h - 1) << 16) / (dst_h - 1)) : 0;

  for (int32_t y = 0; y < dst_h; ++y) {
    const int32_t fy = y * scale_y;
    const int32_t y0 = fy >> 16;
    const int32_t y1 = (y0 + 1 < src_h) ? (y0 + 1) : (src_h - 1);
    const uint32_t wy = static_cast<uint32_t>(fy & 0xFFFF) >> 8;
    const uint32_t iwy = 256U - wy;

    const uint8_t* row0 = src + static_cast<size_t>(y0) * static_cast<size_t>(src_w) * 4U;
    const uint8_t* row1 = src + static_cast<size_t>(y1) * static_cast<size_t>(src_w) * 4U;
    uint8_t* out = dst + static_cast<size_t>(y) * static_cast<size_t>(dst_w) * 4U;

    int32_t fx = 0;
    for (int32_t x = 0; x < dst_w; ++x) {
      const int32_t x0 = fx >> 16;
      const int32_t x1 = (x0 + 1 < src_w) ? (x0 + 1) : (src_w - 1);
      const uint32_t wx = static_cast<uint32_t>(fx & 0xFFFF) >> 8;
      const uint32_t iwx = 256U - wx;

      const uint32_t w00 = iwx * iwy;
      const uint32_t w10 = wx * iwy;
      const uint32_t w01 = iwx * wy;
      const uint32_t w11 = wx * wy;

      const uint8_t* p00 = row0 + static_cast<size_t>(x0) * 4U;
      const uint8_t* p10 = row0 + static_cast<size_t>(x1) * 4U;
      const uint8_t* p01 = row1 + static_cast<size_t>(x0) * 4U;
      const uint8_t* p11 = row1 + static_cast<size_t>(x1) * 4U;

      out[0] = static_cast<uint8_t>(
          (p00[0] * w00 + p10[0] * w10 + p01[0] * w01 + p11[0] * w11 + 32768U) >> 16);
      out[1] = static_cast<uint8_t>(
          (p00[1] * w00 + p10[1] * w10 + p01[1] * w01 + p11[1] * w11 + 32768U) >> 16);
      out[2] = static_cast<uint8_t>(
          (p00[2] * w00 + p10[2] * w10 + p01[2] * w01 + p11[2] * w11 + 32768U) >> 16);
      out[3] = static_cast<uint8_t>(
          (p00[3] * w00 + p10[3] * w10 + p01[3] * w01 + p11[3] * w11 + 32768U) >> 16);

      out += 4;
      fx += scale_x;
    }
  }
}

}  // extern "C"
