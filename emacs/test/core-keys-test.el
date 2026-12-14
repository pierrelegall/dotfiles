;;; core-keys-test.el --- Every binding reaches a real command -*- lexical-binding: t; -*-

;;; Commentary:

;; All bindings are made with `bind-keys' or use-package's :bind, so
;; `personal-keybindings' lists every one of them.

;;; Code:

(require 'test-helper)
(require 'bind-key)

(defun my-test/binding-valid-p (definition)
 "Return non-nil if DEFINITION can be run or used as a prefix."
 (or (null definition)
  (commandp definition)
  (keymapp definition)))

(ert-deftest keys/every-personal-binding-is-a-command ()
 "No binding points to an undefined or non-interactive function."
 (should personal-keybindings)
 (let (invalid)
  (dolist (entry personal-keybindings)
   (pcase-let ((`((,key . ,map) ,command ,_previous) entry))
    (unless (my-test/binding-valid-p command)
     (push (list key (or map 'global-map) command) invalid))))
  (should-not invalid)))

(ert-deftest keys/personal-bindings-are-in-effect ()
 "Each recorded binding is the live definition in its keymap."
 (let (overridden)
  (dolist (entry personal-keybindings)
   (pcase-let* ((`((,key . ,map) ,command ,_previous) entry)
                (keymap (if map (symbol-value map) global-map))
                ;; The binding itself; a remap of its command is fine.
                (live (keymap-lookup keymap key nil t)))
    (unless (eq live command)
     (push (list key map command live) overridden))))
  (should-not overridden)))

(defun my-test/dead-keys (keymap &optional prefix)
 "Return the keys under PREFIX in KEYMAP bound to nothing runnable."
 (let (dead)
  (map-keymap
   (lambda (event definition)
    (let ((key (vconcat prefix (vector event))))
     (cond
      ((keymapp definition)
       (setq dead (append (my-test/dead-keys definition key) dead)))
      ((not (my-test/binding-valid-p definition))
       (push (cons (key-description key) definition) dead)))))
   keymap)
  dead))

(ert-deftest keys/leader-map-has-no-dead-keys ()
 "Every key under the leader runs a command or opens a prefix."
 (should-not (my-test/dead-keys my/leader-map)))

(ert-deftest keys/leader-is-on-C-t ()
 "The leader map answers on \\`C-t'."
 (should (eq (keymap-lookup global-map "C-t t" nil t) #'switch-to-buffer))
 (should (eq (keymap-lookup global-map "C-t C-t" nil t) #'switch-to-buffer))
 (should (eq (keymap-lookup global-map "C-t a a" nil t) #'my/open-notes-actions)))

(ert-deftest keys/leader-h-h-is-eldoc ()
 "\\`C-t h' opens the help map, where \\`h' shows eldoc."
 (should (eq (keymap-lookup global-map "C-t h h" nil t) #'eldoc))
 (should (eq (keymap-lookup global-map "C-t h f" nil t) #'describe-function)))

(ert-deftest keys/kill-and-copy-are-swapped ()
 "\\`C-w' copies and \\`M-w' kills."
 (should (eq (keymap-lookup global-map "C-w" nil t) #'kill-ring-save))
 (should (eq (keymap-lookup global-map "M-w" nil t) #'kill-region)))

(ert-deftest keys/no-C-i-binding ()
 "\\`C-i' stays \\`TAB': only \\`C-S-i' is bound."
 (should-not (keymap-lookup global-map "C-<i>" nil t))
 (should (eq (keymap-lookup global-map "C-S-i" nil t) #'dabbrev-completion)))

(ert-deftest keys/mouse-2-is-unbound ()
 "The middle click does not paste."
 (should-not (keymap-lookup global-map "<mouse-2>" nil t)))

(defmacro my-test/with-default-height (height &rest body)
 "Run BODY with the default face at HEIGHT, restored afterwards."
 (declare (indent 1))
 `(let ((saved-height (face-attribute 'default :height))
        (saved-initial my/font-size-initial-height))
   (unwind-protect
    (progn
     (set-face-attribute 'default nil :height ,height)
     (setq my/font-size-initial-height nil)
     ,@body)
    (set-face-attribute 'default nil :height saved-height)
    (setq my/font-size-initial-height saved-initial))))

(defun my-test/press (keys)
 "Run KEYS as if typed, so commands see them as the last event."
 (execute-kbd-macro (kbd keys)))

(ert-deftest keys/font-size-in-all-buffers ()
 "C-+ and C-- change the font by a point; C-= and C-0 reset it."
 (my-test/with-default-height 140
  (my-test/press "C-+")
  (should (eql (face-attribute 'default :height) 150))
  (my-test/press "C--")
  (my-test/press "C--")
  (should (eql (face-attribute 'default :height) 130))
  (my-test/press "C-=")
  (should (eql (face-attribute 'default :height) 140))
  (my-test/press "C--")
  (my-test/press "C-0")
  (should (eql (face-attribute 'default :height) 140))))

(ert-deftest keys/text-size-in-one-buffer ()
 "C-œ and C-ç change the text size of the current buffer only."
 (with-temp-buffer
  (save-window-excursion
   (switch-to-buffer (current-buffer))
   ;; Batch frames are at the smallest size already: grow first.
   (my-test/press "C-œ")
   (my-test/press "C-œ")
   (should (eql text-scale-mode-amount 2))
   (my-test/press "C-ç")
   (should (eql text-scale-mode-amount 1)))))

(provide 'core-keys-test)
;;; core-keys-test.el ends here
