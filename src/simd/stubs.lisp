;;;; stubs.lisp --- callable stubs for the boring VOPs
;;;;
;;;; Compiled after every VOP-registering file (see
;;;; define-boring-vop.lisp): each stub body compiles to its VOP
;;;; because the VOP is already registered.  Stubs compiled in the
;;;; same file as their VOP were 2-byte JMP-to-self under ASDF
;;;; fasl compilation (empty generator), and FUNCALL on them
;;;; never returned.

(in-package :sb-cpu-features)

(define-boring-stub %sse2-load vector index)
(define-boring-stub %sse2-broadcast-byte byte)
(define-boring-stub %sse2-movemask bytes)
(define-boring-stub %sse2= a b)
(define-boring-stub bsf value)
(define-boring-stub %avx2-broadcast byte)
(define-boring-stub tzcnt value)
