;;;; avx2-sap.lisp --- 32-byte equality over SAP-style windows (GPLv3+)
;;;;
;;;; QUEQ32 compares [VA,pa..pa+32) with [VB,pb..pb+32) as two
;;;; independent 128-bit SSE2 halves (%SSE2-LOAD requires 16-byte
;;;; aligned vector data; callers keep pa/pb 16-aligned or use the
;;;; scalar path).  Bit i (LSB = lowest address) set iff equal.
;;;;
;;;; VOP-only definitions live here; callable stubs live in
;;;; stubs.lisp (see define-boring-vop.lisp for why).

(in-package :sb-vm)

(defknown sb-cpu-features::tzcnt
    ((unsigned-byte 32))
    (unsigned-byte 32)
    (movable flushable)
  :overwrite-fndb-silently t)

(sb-cpu-features::define-boring-vop sb-cpu-features::tzcnt
    ((value unsigned-num :scs (unsigned-reg) :target result))
    (result unsigned-num :scs (unsigned-reg))
  (inst tzcnt result value))

(in-package :sb-cpu-features)

(defun queq32 (va vb pa pb)
  "32-bit equality mask of VA[pa..pa+32) vs VB[pb..pb+32)."
  (declare (type (simple-array (unsigned-byte 8) (*)) va vb)
           (type fixnum pa pb)
           (optimize (speed 3) (safety 0)))
  (sb-sys:with-pinned-objects (va vb)
    (let ((lo (%sse2-movemask (%sse2= (%sse2-load va pa) (%sse2-load vb pb))))
          (hi (%sse2-movemask (%sse2= (%sse2-load va (+ pa 16))
                                      (%sse2-load vb (+ pb 16))))))
      (declare (type (unsigned-byte 16) lo hi))
      (logior lo (ash hi 16)))))
