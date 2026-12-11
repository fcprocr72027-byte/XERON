# syntax=docker/dockerfile:1

# ---- XERON Telegram bot: production image ----
# این ربات با Telegram long-polling کار می‌کنه (نه webhook)، پس سروری که به بیرون
# گوش بده لازم نداره؛ تنها پورتی که این ایمیج باز می‌کنه (اگه PORT ست بشه) یه
# health-check سبکه که خودِ bot.py مدیریتش می‌کنه (نگاه کن به _start_health_check_server).

FROM python:3.11-slim

# لاگ‌های پایتون بدون بافر چاپ بشن تا توی لاگِ هاست فوری دیده بشن
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    DATA_DIR=/data

WORKDIR /app

# فقط requirements رو اول کپی می‌کنیم تا لایه‌ی pip install کش بشه و با هر تغییرِ کد
# دوباره از صفر نصب نشه
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# بقیه‌ی کد
COPY . .

# پوشه‌ی داده‌ی دائمی (در production یه Volume رو همینجا mount کن)
RUN mkdir -p /data

# کاربرِ غیر-root برای امنیتِ بیشتر
RUN useradd --create-home --shell /bin/bash appuser \
    && chown -R appuser:appuser /app /data
USER appuser

# این مقدار صرفاً مستندسازیه؛ پورتِ واقعی از env var PORT (اگه پلتفرم ست کنه) خونده می‌شه
EXPOSE 8080

CMD ["python", "bot.py"]
