import os
import shutil

targets = [
    "owl/owl/common",
    "owl/owl/ll",
    "owl/owl/api",
    "Metaworm/sim",
    "Metaworm/sim/fem",
    "Metaworm/render",
    "Metaworm/interact",
    "."
]

garbage_dirs = ["CMakeFiles", "build", "_CPack_Packages"]
garbage_files = ["CMakeCache.txt", "Makefile", "cmake_install.cmake"]
garbage_exts = [".a", ".o", ".so"]

root_dir = "/app"
print("Start cleaning...")

for target in targets:
    target_path = os.path.join(root_dir, target)
    if not os.path.exists(target_path):
        continue
    
    # 1. Cleaning directories
    for d in garbage_dirs:
        dir_path = os.path.join(target_path, d)
        if os.path.exists(dir_path):
            try:
                shutil.rmtree(dir_path)
                print(f"Deleted dir: {dir_path}")
            except Exception as e:
                print(f"Failed to delete dir {dir_path}: {e}")

    # 2. Cleaning files
    for f in os.listdir(target_path):
        file_path = os.path.join(target_path, f)
        if f in garbage_files or any(f.endswith(ext) for ext in garbage_exts):
            if os.path.isfile(file_path):
                try:
                    os.remove(file_path)
                    print(f"Deleted file: {file_path}")
                except Exception as e:
                    print(f"Failed to delete file {file_path}: {e}")

print("Cleaning finished!")
