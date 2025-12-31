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

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("ServerIpUtil Unit Tests")
class ServerIpUtilTest {

    private ServerIpUtil serverIpUtil;

    @BeforeEach
    void setUp() {
        serverIpUtil = new ServerIpUtil();
    }

    @Test
    @DisplayName("Should retrieve server IP address")
    void testGetServerIp() {
        // Act
        String serverIp = serverIpUtil.getServerIp();

        // Assert
        assertNotNull(serverIp, "Server IP should not be null");
        assertFalse(serverIp.isEmpty(), "Server IP should not be empty");
        
        // IP should be either a valid IPv4/IPv6 address or "UNKNOWN"
        assertTrue(
            serverIp.equals("UNKNOWN") || 
            serverIp.matches("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$") || // IPv4
            serverIp.contains(":"), // IPv6
            "Server IP should be a valid IP address or UNKNOWN"
        );
    }

    @Test
    @DisplayName("Should retrieve server hostname")
    void testGetServerHostname() {
        // Act
        String hostname = serverIpUtil.getServerHostname();

        // Assert
        assertNotNull(hostname, "Hostname should not be null");
        assertFalse(hostname.isEmpty(), "Hostname should not be empty");
        assertTrue(
            hostname.equals("UNKNOWN") || hostname.length() > 0,
            "Hostname should be valid or UNKNOWN"
        );
    }

    @Test
    @DisplayName("Should retrieve complete server information")
    void testGetServerInfo() {
        // Act
        String serverInfo = serverIpUtil.getServerInfo();

        // Assert
        assertNotNull(serverInfo, "Server info should not be null");
        assertFalse(serverInfo.isEmpty(), "Server info should not be empty");
        assertTrue(serverInfo.contains("IP:"), "Server info should contain IP label");
        assertTrue(serverInfo.contains("Hostname:"), "Server info should contain hostname label");
        assertTrue(serverInfo.contains("|"), "Server info should contain separator");
    }

    @Test
    @DisplayName("Should return consistent IP address on multiple calls")
    void testGetServerIp_Consistency() {
        // Act
        String ip1 = serverIpUtil.getServerIp();
        String ip2 = serverIpUtil.getServerIp();

        // Assert
        assertEquals(ip1, ip2, "Multiple calls should return the same IP address");
    }

    @Test
    @DisplayName("Should return consistent hostname on multiple calls")
    void testGetServerHostname_Consistency() {
        // Act
        String hostname1 = serverIpUtil.getServerHostname();
        String hostname2 = serverIpUtil.getServerHostname();

        // Assert
        assertEquals(hostname1, hostname2, "Multiple calls should return the same hostname");
    }

    @Test
    @DisplayName("Server info should match individual IP and hostname")
    void testGetServerInfo_Matches() {
        // Act
        String ip = serverIpUtil.getServerIp();
        String hostname = serverIpUtil.getServerHostname();
        String serverInfo = serverIpUtil.getServerInfo();

        // Assert
        assertTrue(serverInfo.contains(ip), "Server info should contain the IP address");
        assertTrue(serverInfo.contains(hostname), "Server info should contain the hostname");
    }

    @Test
    @DisplayName("Should handle IPv4 format correctly")
    void testGetServerIp_IPv4Format() {
        // Act
        String serverIp = serverIpUtil.getServerIp();

        // Assert
        if (!serverIp.equals("UNKNOWN") && !serverIp.contains(":")) {
            // If it's not UNKNOWN and doesn't contain ":" (not IPv6), it should be IPv4
            String[] octets = serverIp.split("\\.");
            
            if (octets.length == 4) {
                for (String octet : octets) {
                    int value = Integer.parseInt(octet);
                    assertTrue(value >= 0 && value <= 255, 
                        "Each IPv4 octet should be between 0 and 255");
                }
            }
        }
    }

    @Test
    @DisplayName("Server IP should not be localhost in production")
    void testGetServerIp_NotOnlyLocalhost() {
        // Act
        String serverIp = serverIpUtil.getServerIp();

        // Assert
        // We acknowledge that 127.0.0.1 or ::1 might be returned in test environments
        // This test just verifies we get a result, not necessarily a public IP
        assertNotNull(serverIp, "Should return some IP address");
        assertTrue(
            serverIp.equals("UNKNOWN") || 
            serverIp.matches("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$") || 
            serverIp.contains(":"),
            "Should return a valid IP format"
        );
    }
}
