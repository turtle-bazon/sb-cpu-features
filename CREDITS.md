# Credits

## Code derived

- **42nd-at-threadmill** — Hayley Patton, BSD-2-Clause.
  `src/simd/define-boring-vop.lisp`, `bsf.lisp`, `cas-bytes.lisp` and
  `sse2-vops.lisp` are derived from its `Code/x86-64/VOPs/`; the AVX2
  broadcast VOP uses the derived `DEFINE-BORING-VOP`. See
  `LICENSE-42ND-AT-THREADMILL`.

## Design followed

- **SBCL `contrib/sb-simd`** — public domain. The CPUID feature detection in
  `src/features.lisp` follows the `cpuid` / `*-supported-p` structure of
  `contrib/sb-simd` (originally Marco Heisig's sb-simd, which the GitHub
  repository metadata lists as MIT; it has since been merged into SBCL's
  public-domain contrib). No verbatim file from sb-simd is included.
- **SBCL** — public domain. The VOPs use `sb-vm` and the runtime's
  `%CPU-IDENTIFICATION` and AVX OS-state flags.

## Dependencies

- **bordeaux-threads** (MIT) is a test dependency, not derived code.
