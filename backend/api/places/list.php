<?php
require_once __DIR__ . '/../../config/database.php';
require_once __DIR__ . '/../../config/utils.php';

class listHandler
{
    public function handle($method, $input)
    {
        if ($method !== 'GET') {
            return ['status' => 'error', 'message' => 'Method not allowed', 'httpCode' => 405];
        }

        $db = (new Database())->getConnection();

        $conditions = [];
        $params = [];

        if (!empty($input['sport_type'])) {
            $conditions[] = "p.sport_type = ?";
            $params[] = trim($input['sport_type']);
        }

        if (!empty($input['search'])) {
            $conditions[] = "(p.name LIKE ? OR p.address LIKE ? OR p.description LIKE ?)";
            $search = '%' . trim($input['search']) . '%';
            $params[] = $search;
            $params[] = $search;
            $params[] = $search;
        }

        $where = '';
        if (!empty($conditions)) {
            $where = 'WHERE ' . implode(' AND ', $conditions);
        }

        $select = "p.*, u.name AS creator_name, u.photo AS creator_photo, u.username AS creator_username";
        $order = "ORDER BY p.created_at DESC";

        if (!empty($input['lat']) && !empty($input['lng'])) {
            $lat = (float)$input['lat'];
            $lng = (float)$input['lng'];
            $haversine = "(6371 * ACOS(COS(RADIANS(?)) * COS(RADIANS(p.latitude)) * COS(RADIANS(p.longitude) - RADIANS(?)) + SIN(RADIANS(?)) * SIN(RADIANS(p.latitude))))";
            $select .= ", $haversine AS distance";
            $order = "ORDER BY distance ASC";
            $params = array_merge([$lat, $lng, $lat], $params);
        }

        $query = "SELECT $select FROM sports_places p JOIN users u ON p.user_id = u.id $where $order";
        $stmt = $db->prepare($query);
        $stmt->execute($params);
        $places = $stmt->fetchAll();

        return ['status' => 'success', 'data' => $places, 'httpCode' => 200];
    }
}
