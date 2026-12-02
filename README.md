# sb-cpu-features

SBCL CPU feature detection, caching, runtime dispatch, and image-restart
re-probing.

## Detection

On SBCL/x86-64, detection uses CPUID plus SBCL's runtime AVX flags, which
are set after CPUID and the OS XGETBV check.  This is the same information
C runtimes use and does not require `/proc/cpuinfo`.

On other SBCL architectures, `/proc/cpuinfo` (Linux) or `sysctl` (macOS) is
used as a fallback.

## Platform support

| platform | detection |
|----------|-----------|
| SBCL x86-64, any OS (Linux, macOS, Windows, BSD) | CPUID + SBCL XGETBV flags; no `/proc` needed |
| SBCL on Linux ARM | `/proc/cpuinfo` `Features:` line |
| SBCL on macOS ARM64 | `sysctl hw.optional.*` |
| SBCL on another architecture | empty feature list, so dispatchers take `:default` |

The feature list is re-probed at image startup via `SB-EXT:*INIT-HOOKS*`,
so an image moved to another machine reports the new machine's features.

## API

```lisp
(cpu-features)                 ; effective feature keywords
(detected-cpu-features)        ; raw detected list
(cpu-feature-p :avx2)          ; predicate
(refresh-cpu-features)         ; re-probe now
(cpu-vendor)                   ; :intel, :amd, ... or NIL
```

Libraries that cache answers derived from the feature list can register a
function in `*cpu-features-refresh-hooks*`; it is called after every
re-probe, including the one at image startup:

```lisp
(pushnew 'recompute-my-cache sb-cpu-features:*cpu-features-refresh-hooks*)
```

Masking is useful for tests or deliberately constrained runs:

```lisp
(with-cpu-features-disabled (:avx2 :avx512f)
  ...)

(with-cpu-features-only (:sse4.1)
  ...)
```

Dispatch selection:

```lisp
(define-cpu-dispatch select-copy
  (:avx2 copy-avx2)
  (:sse4.1 copy-sse)
  (:default copy-scalar))

(funcall (select-copy) source destination) ; call once per operation
```

`define-cpu-dispatch` defines a zero-argument selector.  It returns the
implementation chosen for this image; the choice is made when the form is
loaded and re-made at image start, after `refresh-cpu-features`, and when
`with-cpu-features-disabled` / `with-cpu-features-only` enters or leaves a
scope.  It is not a feature-list scan on every call.

## Tests

The test system is in a separate file:

```sh
sbcl --non-interactive \
  --eval '(load "~/quicklisp/setup.lisp")' \
  --eval '(push #p"~/sb-cpu-features/" asdf:*central-registry*)' \
  --eval '(asdf:load-system "sb-cpu-features-tests" :force t)' \
  --eval '(sb-cpu-features-tests:run-tests)'
```

## License

GNU General Public License v3.0 or later, except the SIMD VOP files listed in
`LICENSE-42ND-AT-THREADMILL`, which are BSD-2-Clause (Copyright 2021 Hayley
Patton). BSD-2-Clause is compatible with GPLv3, and the BSD notice is retained
as required. See `CREDITS.md` for the derived code and the CPU-detection
credit.
