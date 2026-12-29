;;; my-tools.el --- Proje, CMake, derleme ve biçimlendirme yardımcıları -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'compile)
(require 'project)
(require 'subr-x)
(require 'eglot)

(defun my/project-root ()
  "Proje kök dizinini döndür (CMake/git/pyproject tabanlı)."
  (file-name-as-directory
   (expand-file-name
    (or (locate-dominating-file default-directory "CMakeLists.txt")
        (locate-dominating-file default-directory "pyproject.toml")
        (locate-dominating-file default-directory ".git")
        (when (project-current) (project-root (project-current)))
        default-directory))))

(defun my/compile-at-root (command)
  "Proje kökünde COMMAND komutunu *compilation* içinde çalıştır."
  (let ((default-directory (my/project-root)))
    (compile command)))

(defun my/cmake-available-p ()
  "cmake komutu PATH üzerinde mevcut mu?"
  (or (executable-find "cmake")
      (user-error "cmake bulunamadı. Şu komutla kurabilirsin: sudo pacman -S cmake")))

(defun my/cmake-root-p ()
  "Geçerli proje kökünde CMakeLists.txt var mı?"
  (let ((root (my/project-root)))
    (unless (file-exists-p (expand-file-name "CMakeLists.txt" root))
      (user-error "CMake projesi bulunamadı (%s altında CMakeLists.txt yok)" root))
    root))

;;;###autoload
(defun my/cmake-configure (&optional build-type)
  "CMake projesini yapılandır (build/ klasörüne).
BUILD-TYPE önceden verilmezse etkileşimli sorar (varsayılan: Debug)."
  (interactive)
  (my/cmake-available-p)
  (my/cmake-root-p)
  (let ((type (or build-type
                  (completing-read "CMake build tipi: "
                                   '("Debug" "Release" "RelWithDebInfo" "MinSizeRel")
                                   nil t nil nil "Debug"))))
    (my/compile-at-root
     (format "cmake -S . -B build -DCMAKE_BUILD_TYPE=%s -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
             (shell-quote-argument type)))))

;;;###autoload
(defun my/cmake-build ()
  "CMake projesini paralel derle (gerekirse önce yapılandır)."
  (interactive)
  (my/cmake-available-p)
  (let* ((root (my/cmake-root-p))
         (cache (expand-file-name "build/CMakeCache.txt" root))
         (jobs (num-processors))
         (cmd (if (file-exists-p cache)
                  (format "cmake --build build --parallel %d" jobs)
                (message "İlk derleme: build/ klasörü Debug tipiyle yapılandırılıyor...")
                (format "cmake -S . -B build -DCMAKE_BUILD_TYPE=Debug -DCMAKE_EXPORT_COMPILE_COMMANDS=ON && cmake --build build --parallel %d"
                        jobs))))
    (my/compile-at-root cmd)))

(defun my/cmake-target-name (root)
  "ROOT içindeki CMakeLists.txt dosyasından ilk add_executable hedef adını bul."
  (let ((file (expand-file-name "CMakeLists.txt" root)))
    (when (file-readable-p file)
      (with-temp-buffer
        (insert-file-contents file)
        (when (re-search-forward "add_executable[ \t\n]*([ \t\n]*\\([^ \t\n\r)]+\\)" nil t)
          (match-string 1))))))

(defun my/cmake-executable-path (root)
  "ROOT projesinin derlenmiş çalıştırılabilir dosyasının muhtemel yolunu döndür."
  (let* ((target (or (my/cmake-target-name root)
                     (file-name-nondirectory (directory-file-name root))))
         (build-dir (expand-file-name "build" root))
         (candidates (list (expand-file-name target build-dir)
                           (expand-file-name target (expand-file-name "Debug" build-dir))
                           (expand-file-name target (expand-file-name "Release" build-dir)))))
    (or (cl-find-if #'file-executable-p candidates)
        (car candidates))))

;;;###autoload
(defun my/cmake-run ()
  "Derlenmiş CMake çalıştırılabilir dosyasını proje kökünden çalıştır."
  (interactive)
  (let* ((root (my/cmake-root-p))
         (exe (my/cmake-executable-path root)))
    (unless (file-executable-p exe)
      (user-error "Çalıştırılabilir dosya bulunamadı (%s). Önce C-c b ile derle" exe))
    (let ((default-directory root))
      (async-shell-command (shell-quote-argument exe)
                           (format "*Run %s*" (file-name-nondirectory exe))))))

;;;###autoload
(defun my/cmake-test ()
  "ctest ile testleri çalıştır."
  (interactive)
  (my/cmake-available-p)
  (my/cmake-root-p)
  (my/compile-at-root "ctest --test-dir build --output-on-failure"))

;;;###autoload
(defun my/cmake-debug ()
  "Aktif CMake hedefini GDB ile başlat (gdb kurulu olmalı)."
  (interactive)
  (my/cmake-root-p)
  (unless (executable-find "gdb")
    (user-error "gdb bulunamadı. Kurmak için: sudo pacman -S gdb"))
  (let* ((root (my/project-root))
         (exe (my/cmake-executable-path root))
         (default-directory root))
    (unless (file-executable-p exe)
      (user-error "Önce proje derlenmeli (C-c b). Dosya yok: %s" exe))
    (gdb (format "-i=mi %s" (shell-quote-argument exe)))))

;;;###autoload
(defun my/project-compile ()
  "Proje kökünde genel `compile' komutunu çalıştır (komutu sen belirlersin)."
  (interactive)
  (let ((default-directory (my/project-root)))
    (call-interactively #'compile)))

;;;###autoload
(declare-function consult-ripgrep "consult")

(defun my/project-ripgrep ()
  "Proje kökünde ripgrep ile metin ara."
  (interactive)
  (require 'consult)
  (let ((default-directory (my/project-root)))
    (consult-ripgrep default-directory)))

;;;###autoload
(defun my/ruff-format ()
  "Python tamponunu `ruff format' ile biçimlendir (imleci korur)."
  (interactive)
  (let ((ruff (executable-find "ruff"))
        (out (generate-new-buffer " *ruff-out*"))
        (errfile (make-temp-file "ruff-err"))
        (file (or buffer-file-name "untitled.py")))
    (unwind-protect
        (if (not ruff)
            (user-error "ruff bulunamadı (~/.local/bin/ruff)")
          (let ((code (let ((coding-system-for-write 'utf-8-unix)
                            (coding-system-for-read 'utf-8-unix))
                        (call-process-region (point-min) (point-max) ruff nil
                                             (list out errfile) nil
                                             "format" "--stdin-filename" file "-"))))
            (if (and (numberp code) (= code 0))
                (let ((text (with-current-buffer out (buffer-string))))
                  (unless (equal text (buffer-string))
                    (replace-region-contents (point-min) (point-max) out)))
                (user-error "ruff format hatası: %s"
                            (string-trim
                             (with-temp-buffer
                               (insert-file-contents errfile)
                               (buffer-string)))))))
      (when (buffer-live-p out) (kill-buffer out))
      (ignore-errors (delete-file errfile)))))

;;;###autoload
(defun my/format-buffer ()
  "Biçimlendir: Python -> ruff, LSP -> Eglot, diğerleri -> indent-region."
  (interactive)
  (cond ((derived-mode-p 'python-mode)
         (my/ruff-format))
        ((and (fboundp 'eglot-managed-p) (eglot-managed-p))
         (eglot-format))
        ((use-region-p)
         (indent-region (region-beginning) (region-end)))
        (t
         (indent-region (point-min) (point-max)))))

;;;###autoload
(defun my/eglot-restart ()
  "Mevcut Eglot sunucusunu yeniden başlat."
  (interactive)
  (if (and (eglot-current-server) (fboundp 'eglot-reconnect))
      (call-interactively #'eglot-reconnect)
    (message "Aktif sunucu yok; Eglot sunucusu başlatılıyor...")
    (call-interactively #'eglot)))

(provide 'my-tools)
;;; my-tools.el ends here
