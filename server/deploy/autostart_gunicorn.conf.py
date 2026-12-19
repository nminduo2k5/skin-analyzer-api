# Chuyển hướng lệnh tự khởi động của devbox sang bản mới Clever Skincare.
#
# Lệnh tự khởi động (chạy từ máy chủ ngoài container) vẫn gọi gunicorn trong
# thư mục ~/skin-analyzer-api/server (bản cũ). Gunicorn tự đọc file này trước
# khi chạy, nên ở đây thay tiến trình bằng run_container.sh start: bật
# PostgreSQL (~/pgdata) và bản mới 4 mô hình trên cổng 5000.
#
# Muốn chạy lại bản cũ (rollback): đặt CLEVER_USE_OLD_BUILD=1 khi chạy gunicorn,
# hoặc đổi tên file này.
import datetime
import os
import pwd

if os.environ.get("CLEVER_USE_OLD_BUILD") != "1":
    user = "duongnm"
    home = pwd.getpwnam(user).pw_dir
    script = os.path.join(home, "clever-skincare/server/deploy/run_container.sh")
    log = os.path.join(home, "clever-skincare/server/autostart.log")
    env = {
        "HOME": home,
        "USER": user,
        "LOGNAME": user,
        "PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
        "LANG": "C.UTF-8",
    }
    try:
        with open(log, "a") as f:
            f.write(f"{datetime.datetime.now().isoformat()} autostart -> run_container.sh start (uid {os.getuid()})\n")
        fd = os.open(log, os.O_WRONLY | os.O_APPEND)
        os.dup2(fd, 1)
        os.dup2(fd, 2)
    except OSError:
        pass
    os.chdir(home)
    if os.getuid() == 0:
        # PostgreSQL không chạy bằng root.
        os.execvpe("runuser", ["runuser", "-u", user, "--", "bash", script, "start"], env)
    os.execvpe("bash", ["bash", script, "start"], env)
