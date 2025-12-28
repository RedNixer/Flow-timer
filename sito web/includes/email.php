<?php
/**
 * Email Helper - Point Fight
 * Styled email templates for password reset and notifications
 */

class PointFightEmail
{

    private static $fromEmail = 'noreply@pointfight.it';
    private static $fromName = 'Point Fight';

    /**
     * Send password reset email
     */
    public static function sendPasswordReset($toEmail, $resetCode, $userName = null)
    {
        $subject = '🔑 Reset Password - Point Fight';

        $html = self::getEmailTemplate([
            'title' => 'Reset Password',
            'greeting' => $userName ? "Ciao $userName!" : 'Ciao!',
            'message' => 'Hai richiesto il reset della password. Usa il codice qui sotto per impostarla nuova.',
            'code' => $resetCode,
            'footer_note' => 'Il codice scade tra 1 ora. Se non hai richiesto il reset, ignora questa email.',
        ]);

        return self::send($toEmail, $subject, $html);
    }

    /**
     * Send email using PHP mail()
     */
    public static function send($to, $subject, $htmlBody)
    {
        $headers = [
            'MIME-Version: 1.0',
            'Content-type: text/html; charset=UTF-8',
            'From: ' . self::$fromName . ' <' . self::$fromEmail . '>',
            'Reply-To: ' . self::$fromEmail,
            'X-Mailer: PHP/' . phpversion()
        ];

        return mail($to, $subject, $htmlBody, implode("\r\n", $headers));
    }

    /**
     * Get styled email template
     */
    private static function getEmailTemplate($data)
    {
        $title = $data['title'] ?? '';
        $greeting = $data['greeting'] ?? 'Ciao!';
        $message = $data['message'] ?? '';
        $code = $data['code'] ?? '';
        $footerNote = $data['footer_note'] ?? '';

        return <<<HTML
<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{$title} - Point Fight</title>
</head>
<body style="margin:0; padding:0; font-family:'Segoe UI', Arial, sans-serif; background-color:#0a0a0a;">
    <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="background-color:#0a0a0a;">
        <tr>
            <td align="center" style="padding:40px 20px;">
                <!-- Container -->
                <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="max-width:520px; background:linear-gradient(145deg, #1a1a2e, #16162a); border-radius:24px; border:1px solid rgba(255,255,255,0.1); overflow:hidden;">
                    
                    <!-- Header -->
                    <tr>
                        <td style="padding:40px 40px 20px; text-align:center; background:linear-gradient(135deg, rgba(255,107,53,0.15) 0%, transparent 60%);">
                            <div style="font-size:42px; margin-bottom:16px;">🥊</div>
                            <h1 style="margin:0; font-size:28px; font-weight:800; color:#ffffff; letter-spacing:-0.5px;">
                                <span style="background:linear-gradient(to right, #ff6b35, #ff4444); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text;">POINT FIGHT</span>
                            </h1>
                        </td>
                    </tr>
                    
                    <!-- Content -->
                    <tr>
                        <td style="padding:30px 40px;">
                            <h2 style="margin:0 0 16px; font-size:22px; color:#ffffff; font-weight:700;">{$greeting}</h2>
                            <p style="margin:0 0 30px; font-size:16px; color:#9ca3af; line-height:1.6;">{$message}</p>
                            
                            <!-- Code Box -->
                            <div style="background:rgba(255,107,53,0.1); border:2px solid rgba(255,107,53,0.3); border-radius:16px; padding:24px; text-align:center; margin-bottom:30px;">
                                <p style="margin:0 0 8px; font-size:12px; color:#9ca3af; text-transform:uppercase; letter-spacing:1px;">Il tuo codice</p>
                                <p style="margin:0; font-size:36px; font-weight:800; color:#ff6b35; letter-spacing:8px; font-family:monospace;">{$code}</p>
                            </div>
                            
                            <p style="margin:0; font-size:14px; color:#6b7280; line-height:1.5; text-align:center;">{$footerNote}</p>
                        </td>
                    </tr>
                    
                    <!-- Footer -->
                    <tr>
                        <td style="padding:30px 40px; border-top:1px solid rgba(255,255,255,0.05); text-align:center;">
                            <p style="margin:0 0 8px; font-size:14px; color:#6b7280;">
                                Train Like a Champion 💪
                            </p>
                            <p style="margin:0; font-size:12px; color:#4b5563;">
                                © 2024 Point Fight. Tutti i diritti riservati.
                            </p>
                        </td>
                    </tr>
                    
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
HTML;
    }
}

/**
 * Quick helper function
 */
function sendPasswordResetEmail($email, $code, $name = null)
{
    return PointFightEmail::sendPasswordReset($email, $code, $name);
}
