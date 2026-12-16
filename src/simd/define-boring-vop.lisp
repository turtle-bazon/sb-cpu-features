;;;; Derived from 42nd-at-threadmill
;;;; (https://github.com/telekons/42nd-at-threadmill),
;;;; Copyright 2021 Hayley Patton.  BSD-2-Clause; see
;;;; LICENSE-42ND-AT-THREADMILL.
;;;; Upstream: Code/x86-64/VOPs/define-boring-vop.lisp

(in-package :sb-cpu-features)

(defmacro define-boring-vop (name args result &body generator)
  ;; Registers only the VOP.  Stubs live in stubs.lisp, compiled
  ;; after every VOP file: a stub body compiled in the same file
  ;; as its VOP sees no registered generator under ASDF fasl
  ;; compilation (disassembly: 2-byte JMP-to-self stub), and under
  ;; default safety it compiles to an ordinary tail-call to
  ;; itself (FUNCALL recurses forever).  Upstream loads sources
  ;; with VOPs already registered, which hid both requirements.
  `(sb-vm::define-vop (,name)
     (:translate ,name)
     (:policy :fast-safe)
     (:args ,@(loop for (name nil . rest) in args
                    collect (cons name rest)))
     (:arg-types ,@(mapcar #'second args))
     (:results (,(first result) ,@(rest (rest result))))
     (:result-types ,(second result))
     (:generator 0 ,@generator)))

(defmacro define-boring-stub (name &rest arg-names)
  "Define NAME as a callable stub compiling to its registered VOP.
Use in stubs.lisp, after the file(s) registering the VOPs.
ARG-NAMES are bare lambda-list variables."
  `(defun ,name ,arg-names
     (declare (optimize (speed 3) (safety 0) (debug 0)))
     (,name ,@arg-names)))
