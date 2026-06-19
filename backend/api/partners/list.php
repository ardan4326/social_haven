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

        $where = '';
        if (!empty($conditions)) {
            $where = 'WHERE ' . implode(' AND ', $conditions);
        }

        $page = isset($input['page']) ? max(1, (int)$input['page']) : 1;
        $limit = isset($input['limit']) ? min(100, max(1, (int)$input['limit'])) : 20;
        $offset = ($page - 1) * $limit;

        $sql = "SELECT p.*, u.name AS user_name, u.photo AS user_photo, u.city AS user_city, u.username, u.favorite_sport AS user_favorite_sport
                FROM partner_posts p
                JOIN users u ON p.user_id = u.id
                $where
                ORDER BY p.created_at DESC
                LIMIT $limit OFFSET $offset";
        $stmt = $db->prepare($sql);
        $stmt->execute($params);
        $posts = $stmt->fetchAll();

        $stmt = $db->prepare("SELECT COUNT(*) AS total FROM partner_posts p $where");
        $stmt->execute($params);
        $total = (int)$stmt->fetch()['total'];

        return [
            'status' => 'success',
            'data'   => [
                'posts'       => $posts,
                'total'       => $total,
                'page'        => $page,
                'limit'       => $limit,
                'total_pages' => ceil($total / $limit),
            ],
            'httpCode' => 200,
        ];
    }
}
