<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class nearbyHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            return ['status' => 'error', 'message' => 'Method not allowed', 'httpCode' => 405];
        }

        $db = (new Database())->getConnection();

        $lat = isset($_GET['lat']) ? (float)$_GET['lat'] : null;
        $lng = isset($_GET['lng']) ? (float)$_GET['lng'] : null;
        $radius = isset($_GET['radius']) ? (float)$_GET['radius'] : 50.0;
        $sportType = $_GET['sport_type'] ?? null;
        $limit = min(50, max(1, (int)($_GET['limit'] ?? 20)));
        $currentUserId = null;

        $token = getAuthUser();
        if ($token) {
            $currentUser = verifyToken($db, $token);
            if ($currentUser) {
                $currentUserId = (int)$currentUser['id'];
            }
        }

        $params = [];
        $conditions = [];

        if ($currentUserId) {
            $conditions[] = "u.id != ?";
            $params[] = $currentUserId;
        }

        if ($sportType) {
            $allowedSports = ['Futsal', 'Jogging', 'Badminton'];
            $sportType = ucfirst(strtolower($sportType));
            if (in_array($sportType, $allowedSports)) {
                $conditions[] = "u.favorite_sport = ?";
                $params[] = $sportType;
            }
        }

        $where = '';
        if (!empty($conditions)) {
            $where = 'WHERE ' . implode(' AND ', $conditions);
        }

        $select = "u.id, u.name, u.username, u.photo, u.city, u.favorite_sport, u.gender, u.status";
        $order = "ORDER BY u.name ASC";

        if ($lat !== null && $lng !== null) {
            $haversine = "(6371 * ACOS(COS(RADIANS(?)) * COS(RADIANS(u.latitude)) * COS(RADIANS(u.longitude) - RADIANS(?)) + SIN(RADIANS(?)) * SIN(RADIANS(u.latitude))))";
            $select .= ", $haversine AS distance";
            $having = "HAVING distance IS NOT NULL AND distance <= ?";
            $order = "ORDER BY distance ASC";
            $params = array_merge([$lat, $lng, $lat], $params);
            $params[] = $radius;
        } else {
            $having = '';
        }

        $query = "SELECT $select FROM users u $where $having $order LIMIT $limit";

        try {
            $stmt = $db->prepare($query);
            $stmt->execute($params);
            $users = $stmt->fetchAll();

            return [
                'status' => 'success',
                'data' => $users,
                'total' => count($users),
            ];
        } catch (Exception $e) {
            return ['status' => 'error', 'message' => 'Query failed: ' . $e->getMessage(), 'httpCode' => 500];
        }
    }
}
