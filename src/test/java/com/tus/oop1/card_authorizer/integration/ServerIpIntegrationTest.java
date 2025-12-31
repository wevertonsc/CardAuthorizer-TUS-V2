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


package com.tus.oop1.card_authorizer.integration;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.tus.oop1.card_authorizer.dao.OperationDAO;
import com.tus.oop1.card_authorizer.model.Card;
import com.tus.oop1.card_authorizer.model.History;
import com.tus.oop1.card_authorizer.repo.CardRepo;
import com.tus.oop1.card_authorizer.repo.HistoryRepo;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@DisplayName("Server IP Collection Integration Tests")
class ServerIpIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CardRepo cardRepo;

    @Autowired
    private HistoryRepo historyRepo;

    @Autowired
    private ObjectMapper objectMapper;

    private Card testCard;
    private OperationDAO validOperation;

    @BeforeEach
    void setUp() {
        // Clear history before each test
        historyRepo.deleteAll();

        // Use existing test card from data.sql
        testCard = cardRepo.findCardByNumber("4532015112830366");
        assertNotNull(testCard, "Test card should exist in database");

        // Setup valid operation
        validOperation = new OperationDAO();
        validOperation.setName(testCard.getClient().getName());
        validOperation.setNumber(testCard.getNumber());
        validOperation.setExpiration(testCard.getExpiration());
        validOperation.setCvv(testCard.getCvv());
        validOperation.setEmail(testCard.getClient().getEmail());
        validOperation.setBrand(testCard.getBrand().getName());
        validOperation.setType("PURCHASE");
        validOperation.setValue(100.0f);
    }

    @Test
    @DisplayName("Should collect and store server IP in history during successful operation")
    void testServerIpCollection_Success() throws Exception {
        // Act - Execute operation
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("SUCCESS"));

        // Assert - Verify server IP was stored in history
        List<History> histories = historyRepo.findAll();
        
        assertFalse(histories.isEmpty(), "History record should be created");
        
        History latestHistory = histories.get(histories.size() - 1);
        
        assertAll("Server IP Validation",
            () -> assertNotNull(latestHistory.getServerIp(), 
                "Server IP should not be null"),
            () -> assertFalse(latestHistory.getServerIp().isEmpty(), 
                "Server IP should not be empty"),
            () -> assertTrue(
                latestHistory.getServerIp().equals("UNKNOWN") ||
                latestHistory.getServerIp().matches("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$") ||
                latestHistory.getServerIp().contains(":"),
                "Server IP should be a valid IP address or UNKNOWN")
        );
    }

    @Test
    @DisplayName("Should store server IP for multiple operations")
    void testServerIpCollection_MultipleOperations() throws Exception {
        // Act - Execute first operation
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Execute second operation
        validOperation.setValue(50.0f);
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Assert - Verify server IP was stored in both history records
        List<History> histories = historyRepo.findAll();
        
        assertEquals(2, histories.size(), "Should have two history records");
        
        for (History history : histories) {
            assertNotNull(history.getServerIp(), 
                "Each history record should have a server IP");
            assertFalse(history.getServerIp().isEmpty(), 
                "Server IP should not be empty");
        }

        // Both operations should have the same server IP (same server)
        assertEquals(histories.get(0).getServerIp(), histories.get(1).getServerIp(),
            "Both operations should have the same server IP");
    }

    @Test
    @DisplayName("Should include all required history fields including server IP")
    void testHistoryCompleteness() throws Exception {
        // Act
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Assert
        List<History> histories = historyRepo.findAll();
        History history = histories.get(0);

        assertAll("Complete History Record",
            () -> assertNotNull(history.getId(), "Should have ID"),
            () -> assertNotNull(history.getCard(), "Should have card reference"),
            () -> assertNotNull(history.getDateOperation(), "Should have operation date"),
            () -> assertNotNull(history.getBalance(), "Should have balance"),
            () -> assertNotNull(history.getValueOperation(), "Should have operation value"),
            () -> assertNotNull(history.getTypeOperation(), "Should have operation type"),
            () -> assertNotNull(history.getServerIp(), "Should have server IP"),
            () -> assertNotNull(history.getMessages(), "Should have message reference")
        );
    }

    @Test
    @DisplayName("Should store server IP even for operations with exact balance")
    void testServerIpCollection_ExactBalance() throws Exception {
        // Arrange - Set operation value to exact balance
        Float exactBalance = testCard.getBalance();
        validOperation.setValue(exactBalance);

        // Act
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Assert
        List<History> histories = historyRepo.findAll();
        History history = histories.get(0);

        assertNotNull(history.getServerIp(), "Server IP should be collected even for exact balance operations");
        assertEquals(0.0f, history.getBalance(), "Balance should be zero");
    }

    @Test
    @DisplayName("Should not store server IP for failed operations")
    void testServerIpNotStored_FailedOperation() throws Exception {
        // Arrange - Create operation with invalid CVV
        validOperation.setCvv("999");

        // Act
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("ERROR"));

        // Assert - No history should be created for failed operations
        List<History> histories = historyRepo.findAll();
        assertTrue(histories.isEmpty(), "No history should be created for failed operations");
    }

    @Test
    @DisplayName("Should verify server IP format is valid")
    void testServerIpFormat() throws Exception {
        // Act
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Assert
        List<History> histories = historyRepo.findAll();
        History history = histories.get(0);
        String serverIp = history.getServerIp();

        if (!serverIp.equals("UNKNOWN")) {
            // If not UNKNOWN, it should be a valid IP format
            boolean isValidIPv4 = serverIp.matches("^(?:[0-9]{1,3}\\.){3}[0-9]{1,3}$");
            boolean isValidIPv6 = serverIp.contains(":");
            
            assertTrue(isValidIPv4 || isValidIPv6, 
                String.format("Server IP '%s' should be in valid IPv4 or IPv6 format", serverIp));
        }
    }

    @Test
    @DisplayName("Should persist server IP data correctly in database")
    void testServerIpPersistence() throws Exception {
        // Act - Execute operation
        mockMvc.perform(post("/api/v1/operation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(validOperation)))
                .andExpect(status().isOk());

        // Get the saved history record
        List<History> histories = historyRepo.findAll();
        History savedHistory = histories.get(0);
        String originalServerIp = savedHistory.getServerIp();
        Long historyId = savedHistory.getId();

        // Retrieve the same record from database again
        History retrievedHistory = historyRepo.findById(historyId)
            .orElseThrow(() -> new AssertionError("History record not found"));

        // Assert - Server IP should persist correctly
        assertEquals(originalServerIp, retrievedHistory.getServerIp(),
            "Server IP should persist correctly in database");
    }
}
