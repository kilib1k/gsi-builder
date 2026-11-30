# Architecture decision: A64

Device properties received from Redmi A1+:

- `ro.product.cpu.abi=armeabi-v7a`
- `ro.product.cpu.abilist=armeabi-v7a,armeabi`
- `ro.zygote=zygote32`
- `ro.vendor.product.cpu.abilist=armeabi-v7a,armeabi`

This proves the installed Android userspace and zygote are 32-bit. It does not by itself reveal the Binder driver width. The project therefore targets A64 (32-bit userspace with 64-bit Binder) as requested, but the final image must be checked against the device's Binder configuration before flashing.

## Android 13 patch status

The public crDroid GSI instructions currently found document `a64_bvN4` together with an A64 conversion patch for a newer Android 16 / Lineage 23.2 tree. That patch is not assumed to be compatible with crDroid 13.0. The build workflow intentionally requires an explicit patch URL and applies it with `git apply --check` before making any source changes.

Do not flash an image merely because compilation succeeded. Verify its userspace/Binder combination and test boot with a recovery/fastbootd route appropriate for the device.
