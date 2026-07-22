<?php
require_once __DIR__ . '/../../config/database.php';

header('Content-Type: application/json');

try {
    $db = (new Database())->getConnection();

    // Show distinct sport_type values in events table
    $stmt = $db->query("SELECT DISTINCT sport_type, COUNT(*) as count FROM events GROUP BY sport_type");
    $sportTypes = $stmt->fetchAll();

    // Show all events with their raw sport_type
    $stmt = $db->query("SELECT e.id, e.title, e.sport_type, HEX(e.sport_type) as sport_type_hex, e.status, e.event_date FROM events e ORDER BY e.id DESC LIMIT 20");
    $events = $stmt->fetchAll();

    // Check ENUM definition
    $stmt = $db->query("SHOW COLUMNS FROM events WHERE Field = 'sport_type'");
    $columnDef = $stmt->fetch();

    echo json_encode([
        'status' => 'success',
        'sport_type_counts' => $sportTypes,
        'recent_events' => $events,
        'column_definition' => $columnDef,
    ], JSON_PRETTY_PRINT);
} catch (Exception $e) {
    echo json_encode(['status' => 'error', 'message' => $e->getMessage()]);
}
