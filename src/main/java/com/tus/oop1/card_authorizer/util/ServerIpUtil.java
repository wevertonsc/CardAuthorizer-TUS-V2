/*
+- - - - - - - - - - - - - - - - - - - - - - - - - - - -+
| TUS - Technology University Shannon - Athlone         |
| Container Design and Deployment - (AL_KCNCM_9_1) 29433|
+- - - - - - - - - - - - - - - - - - - - - - - - - - - -+
| Candidate: Weverton de Souza Castanho		            |
| Email: wevertonsc@gmail.com				            |
| Data: 31.DECEMBER.2025					            |
+- - - - - - - - - - - - - - - - - - - - - - - - - - - -+
*/

package com.tus.oop1.card_authorizer.util;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.net.InetAddress;
import java.net.UnknownHostException;

/**
 * Utility class to retrieve server IP address information.
 * Provides methods to get the local IP address of the server
 * where the application is running.
 */
@Slf4j
@Component
public class ServerIpUtil {

    /**
     * Gets the server's IP address.
     * 
     * @return The IP address of the server as a String, or "UNKNOWN" if unable to determine
     */
    public String getServerIp() {
        try {
            InetAddress inetAddress = InetAddress.getLocalHost();
            String ipAddress = inetAddress.getHostAddress();
            log.info("Server IP address obtained: {}", ipAddress);
            return ipAddress;
        } catch (UnknownHostException e) {
            log.error("Unable to determine server IP address: {}", e.getMessage());
            return "UNKNOWN";
        }
    }

    /**
     * Gets the server's hostname.
     * 
     * @return The hostname of the server as a String, or "UNKNOWN" if unable to determine
     */
    public String getServerHostname() {
        try {
            InetAddress inetAddress = InetAddress.getLocalHost();
            String hostname = inetAddress.getHostName();
            log.info("Server hostname obtained: {}", hostname);
            return hostname;
        } catch (UnknownHostException e) {
            log.error("Unable to determine server hostname: {}", e.getMessage());
            return "UNKNOWN";
        }
    }

    /**
     * Gets complete server information including IP and hostname.
     * 
     * @return A formatted string with server IP and hostname
     */
    public String getServerInfo() {
        try {
            InetAddress inetAddress = InetAddress.getLocalHost();
            String info = String.format("IP: %s | Hostname: %s", 
                inetAddress.getHostAddress(), 
                inetAddress.getHostName());
            log.info("Server info obtained: {}", info);
            return info;
        } catch (UnknownHostException e) {
            log.error("Unable to determine server information: {}", e.getMessage());
            return "IP: UNKNOWN | Hostname: UNKNOWN";
        }
    }
}
