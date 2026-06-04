import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from typing import Optional

from app.config import settings


class EmailService:
    @staticmethod
    def send_email(
        to_email: str,
        subject: str,
        html_content: str,
    ) -> bool:
        if not all([settings.SMTP_HOST, settings.SMTP_USER, settings.SMTP_PASSWORD]):
            print(f"[DEV] Email would be sent to {to_email}: {subject}")
            print(f"[DEV] Content: {html_content[:200]}...")
            return True

        try:
            msg = MIMEMultipart("alternative")
            msg["From"] = settings.SMTP_USER
            msg["To"] = to_email
            msg["Subject"] = subject

            msg.attach(MIMEText(html_content, "html"))

            with smtplib.SMTP(settings.SMTP_HOST, settings.SMTP_PORT) as server:
                server.starttls()
                server.login(settings.SMTP_USER, settings.SMTP_PASSWORD)
                server.send_message(msg)

            return True
        except Exception as e:
            print(f"Failed to send email: {e}")
            return False

    @staticmethod
    def send_verification_email(to_email: str, token: str) -> bool:
        verification_url = f"{settings.FRONTEND_URL}/verify-email?token={token}"
        subject = "Verify your VAULT account"
        html = f"""
        <html>
        <body style="font-family: Arial, sans-serif; padding: 20px;">
            <h2>Welcome to VAULT!</h2>
            <p>Thank you for creating an account. Please verify your email address by clicking the button below:</p>
            <a href="{verification_url}" 
               style="display: inline-block; padding: 12px 24px; background-color: #1E3A5F; color: white; 
                      text-decoration: none; border-radius: 5px; margin: 20px 0;">
                Verify Email
            </a>
            <p>Or copy this link into your browser:</p>
            <p>{verification_url}</p>
            <p>This link expires in {settings.VERIFICATION_TOKEN_EXPIRE_HOURS} hours.</p>
            <p>If you did not create an account, please ignore this email.</p>
        </body>
        </html>
        """
        return EmailService.send_email(to_email, subject, html)

    @staticmethod
    def send_password_reset_email(to_email: str, token: str) -> bool:
        reset_url = f"{settings.FRONTEND_URL}/reset-password?token={token}"
        subject = "Reset your VAULT password"
        html = f"""
        <html>
        <body style="font-family: Arial, sans-serif; padding: 20px;">
            <h2>Password Reset Request</h2>
            <p>You have requested to reset your password. Click the button below to set a new password:</p>
            <a href="{reset_url}" 
               style="display: inline-block; padding: 12px 24px; background-color: #1E3A5F; color: white; 
                      text-decoration: none; border-radius: 5px; margin: 20px 0;">
                Reset Password
            </a>
            <p>Or copy this link into your browser:</p>
            <p>{reset_url}</p>
            <p>This link expires in {settings.RESET_TOKEN_EXPIRE_HOURS} hour(s).</p>
            <p>If you did not request a password reset, please ignore this email.</p>
        </body>
        </html>
        """
        return EmailService.send_email(to_email, subject, html)


email_service = EmailService()
