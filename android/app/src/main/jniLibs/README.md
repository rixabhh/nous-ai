# Native runtime provenance

`arm64-v8a/libomp.so` is the Android OpenMP runtime from Android NDK
28.2.13676358 (`clang/19/lib/linux/aarch64`). It is packaged because
`llama_flutter_android` 0.2.6 links `libggml-cpu.so` against `libomp.so` but
does not include that runtime in its Android artifact.

Source: LLVM OpenMP as distributed in the Android NDK. License: Apache-2.0
with LLVM exceptions. Binary SHA-256:
`55DEDB923405C99E208F5D00DC70ABE09912B532FF4E1A49D88E7A375DAFD20C`.
