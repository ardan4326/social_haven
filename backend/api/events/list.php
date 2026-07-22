<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class listHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            sendResponse('error', 'Method not allowed', null, 405);
        }

        $db = (new Database())->getConnection();

        $sportType = $_GET['sport_type'] ?? null;
        $page = max(1, (int)($_GET['page'] ?? 1));
        $limit = min(50, max(1, (int)($_GET['limit'] ?? 10)));
        $search = $_GET['search'] ?? null;
        $userId = $_GET['user_id'] ?? null;
        $offset = ($page - 1) * $limit;

        $where = ["e.status != 'cancelled'"];
        $params = [];

        if ($sportType) {
            $allowedSports = ['Futsal', 'Jogging', 'Badminton'];
            if (in_array($sportType, $allowedSports)) {
                $where[] = "e.sport_type = ?";
                $params[] = $sportType;
            }
        }

        if ($search) {
            $where[] = "(e.title LIKE ? OR e.location LIKE ?)";
            $searchTerm = '%' . $search . '%';
            $params[] = $searchTerm;
            $params[] = $searchTerm;
        }

        if ($userId) {
            $where[] = "e.creator_id = ?";
            $params[] = $userId;
        }

        $whereClause = implode(' AND ', $where);

        $stmt = $db->prepare("SELECT COUNT(*) as total FROM events e WHERE $whereClause");
        $stmt->execute($params);
        $total = (int)$stmt->fetch()['total'];

        $sql = "SELECT e.*, u.name as creator_name, u.photo as creator_photo,
                (SELECT COUNT(*) FROM event_participants WHERE event_id = e.id) as participant_count
                FROM events e
                INNER JOIN users u ON e.creator_id = u.id
                WHERE $whereClause
                ORDER BY e.event_date DESC, e.event_time DESC
                LIMIT $limit OFFSET $offset";

        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        $events = $stmt->fetchAll();

        return [
            'status' => 'success',
            'message' => 'Events retrieved',
            'data' => [
                'events' => $events,
                'total' => $total,
                'page' => $page,
                'limit' => $limit,
                'total_pages' => ceil($total / $limit)
            ]
        ];
    }
}
