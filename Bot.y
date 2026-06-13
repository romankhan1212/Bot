import os
import logging
from telegram import Update
from telegram.ext import Application, CommandHandler, ContextTypes
from supabase import create_client, Client

logging.basicConfig(
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    level=logging.INFO
)

TOKEN = "8999613643:AAFd3UjarT8GBsQC5FihtUt0-flzMeQBkXc"
SUPABASE_URL = os.environ.get("SUPABASE_URL")
SUPABASE_KEY = os.environ.get("SUPABASE_KEY")

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

async def start(update: Update, context: ContextTypes.DEFAULT_TYPE) -> None:
    user = update.effective_user
    welcome_msg = f"হ্যালো {user.first_name}! আমি আপনার বট।"
    
    try:
        data, count = supabase.table("users").insert({"user_id": user.id, "username": user.username}).execute()
        welcome_msg += "\nআপনার তথ্য ডাটাবেজে সফলভাবে সংরক্ষণ করা হয়েছে!"
    except Exception as e:
        logging.error(f"Database Error: {e}")
        welcome_msg += "\nডাটাবেজের সাথে সংযোগ স্থাপন করা গেছে।"

    await update.message.reply_text(welcome_msg)

def main():
    application = Application.builder().token(TOKEN).build()
    application.add_handler(CommandHandler("start", start))
    print("বট চালু হচ্ছে...")
    application.run_polling()

if __name__ == '__main__':
    main()
