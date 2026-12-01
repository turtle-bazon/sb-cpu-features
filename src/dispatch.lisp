(in-package #:sb-cpu-features)

(defvar *cpu-dispatch-refreshers* nil
  "Refresh functions for every DEFINE-CPU-DISPATCH form, run by
RESELECT-CPU-DISPATCHES when the effective feature set changes.")

(defvar *reselecting-cpu-dispatches* nil)

(defun reselect-cpu-dispatches ()
  "Re-run every registered dispatcher's selector.

Called after REFRESH-CPU-FEATURES (so image restart and an explicit re-probe
pick the new machine's implementations) and by WITH-CPU-FEATURES-DISABLED and
WITH-CPU-FEATURES-ONLY (so a masked scope is observed by the dispatchers too).
The guard makes a selector that triggers a lazy feature probe safe."
  (unless *reselecting-cpu-dispatches*
    (let ((*reselecting-cpu-dispatches* t))
      (dolist (refresh *cpu-dispatch-refreshers*)
        (funcall refresh)))))

(pushnew 'reselect-cpu-dispatches *cpu-features-refresh-hooks*)

(defmacro define-cpu-dispatch (name &body clauses)
  "Define a zero-argument function NAME that returns the implementation
selected for this image.  Clauses are (:FEATURE FUNCTION) and :DEFAULT is
required.

Example:

  (define-cpu-dispatch select-copy
    (:avx2 copy-avx2)
    (:sse4.1 copy-sse)
    (:default copy-scalar))

The function is a selector, not a wrapper: bind/call its result once per
operation.  The selection is made when the form is loaded and re-made at
image start, after REFRESH-CPU-FEATURES, and when WITH-CPU-FEATURES-DISABLED
or WITH-CPU-FEATURES-ONLY changes the effective feature set; it is not a
feature-list scan on every call."
  (let ((default nil)
        (forms nil))
    (labels ((designator-form (implementation)
               (if (and (consp implementation)
                        (eq (car implementation) 'function))
                   implementation
                   `(function ,implementation))))
      (dolist (clause clauses)
        (destructuring-bind (feature implementation) clause
          (if (eq feature :default)
              (setf default (designator-form implementation))
              (push `((cpu-feature-p ,feature) ,(designator-form implementation))
                    forms))))
      (unless default
        (error "DEFINE-CPU-DISPATCH ~S has no :DEFAULT clause" name))
      (let* ((package (or (symbol-package name) *package*))
             (cache (intern (format nil "*~A-IMPLEMENTATION*" name) package))
             (refresh (intern (format nil "REFRESH-~A-DISPATCH" name) package))
             (selector `(cond ,@(nreverse forms)
                              (t ,default))))
        `(progn
           (defvar ,cache nil
             ,(format nil "Implementation selected for ~A at image start." name))
           (defun ,name ()
             ,cache)
           (defun ,refresh ()
             (setf ,cache ,selector))
           (,refresh)
           (pushnew ',refresh *cpu-dispatch-refreshers*)
           ',name)))))
