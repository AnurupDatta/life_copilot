from apscheduler.schedulers.background import BackgroundScheduler
from apscheduler.triggers.cron import CronTrigger
import subprocess

scheduler = BackgroundScheduler()
scheduler.start()

def schedule_script(script_path: str, cron_expr: str, args: str = ""):
    def job():
        cmd = f"python {script_path} {args}" if args else f"python {script_path}"
        subprocess.Popen(cmd, shell=True)
    trigger = CronTrigger.from_crontab(cron_expr)
    scheduler.add_job(job, trigger)
    return f"Scheduled {script_path} with cron '{cron_expr}' and args '{args}'"