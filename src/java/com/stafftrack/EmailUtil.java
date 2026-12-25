
package com.stafftrack;

import java.util.Properties;
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

public class EmailUtil {

    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";

    public static void sendEmail(
            String recipient,
            String subject,
            String messageText
    ) throws Exception {

        String senderEmail =
                System.getenv("STAFFTRACK_EMAIL");

        String appPassword =
                System.getenv("STAFFTRACK_APP_PASSWORD");

        if (senderEmail == null || senderEmail.trim().isEmpty()
                || appPassword == null || appPassword.trim().isEmpty()) {

            throw new Exception(
                "Email configuration is missing. "
                + "Please configure STAFFTRACK_EMAIL "
                + "and STAFFTRACK_APP_PASSWORD."
            );
        }

        appPassword = appPassword.replaceAll("\\s+", "");

        Properties properties = new Properties();

        properties.put("mail.smtp.host", SMTP_HOST);
        properties.put("mail.smtp.port", SMTP_PORT);
        properties.put("mail.smtp.auth", "true");
        properties.put("mail.smtp.starttls.enable", "true");
        properties.put("mail.smtp.starttls.required", "true");
        properties.put("mail.smtp.ssl.protocols", "TLSv1.2");
        properties.put("mail.smtp.connectiontimeout", "10000");
        properties.put("mail.smtp.timeout", "10000");
        properties.put("mail.smtp.writetimeout", "10000");

        final String username = senderEmail;
        final String password = appPassword;

        Session session = Session.getInstance(
            properties,
            new Authenticator() {
                @Override
                protected PasswordAuthentication
                        getPasswordAuthentication() {

                    return new PasswordAuthentication(
                        username, password
                    );
                }
            }
        );

        Message email = new MimeMessage(session);

        email.setFrom(new InternetAddress(senderEmail));

        email.setRecipients(
            Message.RecipientType.TO,
            InternetAddress.parse(recipient)
        );

        email.setSubject(subject);
        email.setText(messageText);

        Transport.send(email);
    }
}
