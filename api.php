<?php
/**
 * AI Arsenal - API Endpoints
 * RESTful API for frontend communication
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

// Get request method and action
$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// Route requests
try {
    switch ($action) {
        // ========== GET REQUESTS ==========
        case 'categories':
            getCategories();
            break;
            
        case 'tools':
            getTools();
            break;
            
        case 'tool':
            getTool($_GET['id'] ?? 0);
            break;
            
        case 'prompts':
            getPrompts($_GET['tool_id'] ?? 0);
            break;
            
        case 'videos':
            getVideos($_GET['tool_id'] ?? 0);
            break;
            
        case 'trainings':
            getTrainings($_GET['tool_id'] ?? 0);
            break;
            
        case 'stats':
            getStats();
            break;
            
        case 'dashboard':
            getDashboardStats();
            break;
            
        // ========== POST REQUESTS ==========
        case 'login':
            adminLogin();
            break;
            
        case 'add_tool':
            addTool();
            break;
            
        case 'add_category':
            addCategory();
            break;
            
        case 'add_prompt':
            addPrompt();
            break;
            
        case 'add_video':
            addVideo();
            break;
            
        case 'add_training':
            addTraining();
            break;
            
        // ========== DELETE REQUESTS ==========
        case 'delete_tool':
            deleteTool($_POST['id'] ?? 0);
            break;
            
        case 'delete_category':
            deleteCategory($_POST['id'] ?? 0);
            break;
            
        case 'delete_prompt':
            deletePrompt($_POST['id'] ?? 0);
            break;
            
        // ========== TRACKING ==========
        case 'track_view':
            trackToolView($_POST['tool_id'] ?? 0);
            break;
            
        case 'track_click':
            trackToolClick($_POST['tool_id'] ?? 0);
            break;
            
        case 'track_visit':
            trackVisit();
            break;
            
        default:
            response(['error' => 'Invalid action'], 400);
    }
} catch (Exception $e) {
    response(['error' => $e->getMessage()], 500);
}

// ========== FUNCTIONS ==========

function getCategories() {
    $db = getDB();
    $stmt = $db->query("SELECT * FROM categories ORDER BY sort_order");
    $categories = $stmt->fetchAll();
    response(['success' => true, 'data' => $categories]);
}

function getTools() {
    $db = getDB();
    $category = $_GET['category'] ?? 'all';
    $price = $_GET['price'] ?? 'all';
    $search = $_GET['search'] ?? '';
    
    $sql = "SELECT t.*, c.name as category_name, c.icon as category_icon, c.slug as category_slug 
            FROM tools t 
            INNER JOIN categories c ON t.category_id = c.id 
            WHERE t.is_active = 1";
    
    $params = [];
    
    if ($category !== 'all') {
        $sql .= " AND c.slug = :category";
        $params[':category'] = $category;
    }
    
    if ($price !== 'all') {
        $sql .= " AND t.price_type = :price";
        $params[':price'] = $price;
    }
    
    if (!empty($search)) {
        $sql .= " AND (t.name LIKE :search OR t.description LIKE :search)";
        $params[':search'] = "%$search%";
    }
    
    $sql .= " ORDER BY c.sort_order, t.name";
    
    $stmt = $db->prepare($sql);
    $stmt->execute($params);
    $tools = $stmt->fetchAll();
    
    response(['success' => true, 'data' => $tools]);
}

function getTool($id) {
    if (!$id) {
        response(['error' => 'Tool ID required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("SELECT t.*, c.name as category_name, c.icon as category_icon 
                          FROM tools t 
                          INNER JOIN categories c ON t.category_id = c.id 
                          WHERE t.id = :id");
    $stmt->execute([':id' => $id]);
    $tool = $stmt->fetch();
    
    if (!$tool) {
        response(['error' => 'Tool not found'], 404);
    }
    
    response(['success' => true, 'data' => $tool]);
}

function getPrompts($toolId) {
    $db = getDB();
    
    if ($toolId) {
        $stmt = $db->prepare("SELECT * FROM prompts WHERE tool_id = :tool_id AND is_active = 1 ORDER BY sort_order");
        $stmt->execute([':tool_id' => $toolId]);
    } else {
        $stmt = $db->query("SELECT p.*, t.name as tool_name FROM prompts p 
                           INNER JOIN tools t ON p.tool_id = t.id 
                           WHERE p.is_active = 1 ORDER BY p.created_at DESC");
    }
    
    $prompts = $stmt->fetchAll();
    response(['success' => true, 'data' => $prompts]);
}

function getVideos($toolId) {
    $db = getDB();
    
    if ($toolId) {
        $stmt = $db->prepare("SELECT * FROM videos WHERE tool_id = :tool_id AND is_active = 1 ORDER BY sort_order");
        $stmt->execute([':tool_id' => $toolId]);
    } else {
        $stmt = $db->query("SELECT v.*, t.name as tool_name FROM videos v 
                           INNER JOIN tools t ON v.tool_id = t.id 
                           WHERE v.is_active = 1 ORDER BY v.created_at DESC");
    }
    
    $videos = $stmt->fetchAll();
    response(['success' => true, 'data' => $videos]);
}

function getTrainings($toolId) {
    $db = getDB();
    
    if ($toolId) {
        $stmt = $db->prepare("SELECT * FROM trainings WHERE tool_id = :tool_id AND is_active = 1 ORDER BY sort_order");
        $stmt->execute([':tool_id' => $toolId]);
    } else {
        $stmt = $db->query("SELECT tr.*, t.name as tool_name FROM trainings tr 
                           INNER JOIN tools t ON tr.tool_id = t.id 
                           WHERE tr.is_active = 1 ORDER BY tr.created_at DESC");
    }
    
    $trainings = $stmt->fetchAll();
    response(['success' => true, 'data' => $trainings]);
}

function getStats() {
    $db = getDB();
    
    // Get today's stats
    $stmt = $db->prepare("SELECT * FROM site_stats WHERE stat_date = CURDATE()");
    $stmt->execute();
    $today = $stmt->fetch();
    
    if (!$today) {
        // Create today's record
        $db->exec("INSERT INTO site_stats (stat_date, total_visits, unique_visitors, online_users) 
                  VALUES (CURDATE(), 0, 0, " . rand(2, 10) . ")");
        $today = ['total_visits' => 0, 'unique_visitors' => 0, 'online_users' => rand(2, 10)];
    }
    
    // Get total tools count
    $toolsStmt = $db->query("SELECT COUNT(*) as count FROM tools WHERE is_active = 1");
    $toolsCount = $toolsStmt->fetch()['count'];
    
    // Get category counts
    $catStmt = $db->query("SELECT c.id, c.name, c.icon, COUNT(t.id) as tool_count 
                          FROM categories c 
                          LEFT JOIN tools t ON c.id = t.category_id AND t.is_active = 1 
                          GROUP BY c.id ORDER BY c.sort_order");
    $categories = $catStmt->fetchAll();
    
    response([
        'success' => true,
        'data' => [
            'total_visits' => $today['total_visits'],
            'online_users' => $today['online_users'],
            'total_tools' => $toolsCount,
            'categories' => $categories
        ]
    ]);
}

function getDashboardStats() {
    $db = getDB();
    $stmt = $db->query("CALL sp_get_dashboard_stats()");
    $stats = $stmt->fetch();
    response(['success' => true, 'data' => $stats]);
}

function adminLogin() {
    $data = json_decode(file_get_contents('php://input'), true);
    $username = $data['username'] ?? '';
    $password = $data['password'] ?? '';
    
    if (empty($username) || empty($password)) {
        response(['error' => 'Username and password required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("SELECT * FROM admin_users WHERE username = :username AND is_active = 1");
    $stmt->execute([':username' => $username]);
    $user = $stmt->fetch();
    
    if (!$user || !password_verify($password, $user['password'])) {
        response(['error' => 'Invalid credentials'], 401);
    }
    
    // Update last login
    $db->prepare("UPDATE admin_users SET last_login = NOW() WHERE id = :id")
       ->execute([':id' => $user['id']]);
    
    // Create session token (in production, use proper JWT)
    session_start();
    $_SESSION['admin_logged_in'] = true;
    $_SESSION['admin_id'] = $user['id'];
    $_SESSION['admin_username'] = $user['username'];
    
    response(['success' => true, 'message' => 'Login successful']);
}

function addTool() {
    checkAuth();
    
    $data = json_decode(file_get_contents('php://input'), true);
    
    $required = ['name', 'category_id', 'price_type', 'url'];
    foreach ($required as $field) {
        if (empty($data[$field])) {
            response(['error' => "Field $field is required"], 400);
        }
    }
    
    $db = getDB();
    $stmt = $db->prepare("INSERT INTO tools (slug, name, category_id, price_type, url, icon, description) 
                         VALUES (:slug, :name, :category_id, :price_type, :url, :icon, :description)");
    
    $slug = slugify($data['name']);
    
    $stmt->execute([
        ':slug' => $slug,
        ':name' => $data['name'],
        ':category_id' => $data['category_id'],
        ':price_type' => $data['price_type'],
        ':url' => $data['url'],
        ':icon' => $data['icon'] ?? '🤖',
        ':description' => $data['description'] ?? ''
    ]);
    
    response(['success' => true, 'message' => 'Tool added', 'id' => $db->lastInsertId()]);
}

function addCategory() {
    checkAuth();
    
    $data = json_decode(file_get_contents('php://input'), true);
    
    if (empty($data['name'])) {
        response(['error' => 'Name is required'], 400);
    }
    
    $db = getDB();
    $slug = $data['slug'] ?? slugify($data['name']);
    
    $stmt = $db->prepare("INSERT INTO categories (slug, name, icon, css_class) 
                         VALUES (:slug, :name, :icon, :css_class)");
    
    $stmt->execute([
        ':slug' => $slug,
        ':name' => $data['name'],
        ':icon' => $data['icon'] ?? '🔧',
        ':css_class' => 'cat-' . $slug
    ]);
    
    response(['success' => true, 'message' => 'Category added', 'id' => $db->lastInsertId()]);
}

function addPrompt() {
    checkAuth();
    
    $data = json_decode(file_get_contents('php://input'), true);
    
    if (empty($data['tool_id']) || empty($data['prompt_text'])) {
        response(['error' => 'Tool ID and prompt text required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("INSERT INTO prompts (tool_id, title, prompt_text) 
                         VALUES (:tool_id, :title, :prompt_text)");
    
    $stmt->execute([
        ':tool_id' => $data['tool_id'],
        ':title' => $data['title'] ?? 'Prompt',
        ':prompt_text' => $data['prompt_text']
    ]);
    
    response(['success' => true, 'message' => 'Prompt added', 'id' => $db->lastInsertId()]);
}

function addVideo() {
    checkAuth();
    
    $data = json_decode(file_get_contents('php://input'), true);
    
    if (empty($data['tool_id']) || empty($data['video_url'])) {
        response(['error' => 'Tool ID and video URL required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("INSERT INTO videos (tool_id, title, description, video_url) 
                         VALUES (:tool_id, :title, :description, :video_url)");
    
    $stmt->execute([
        ':tool_id' => $data['tool_id'],
        ':title' => $data['title'] ?? 'Video',
        ':description' => $data['description'] ?? '',
        ':video_url' => $data['video_url']
    ]);
    
    response(['success' => true, 'message' => 'Video added', 'id' => $db->lastInsertId()]);
}

function addTraining() {
    checkAuth();
    
    $data = json_decode(file_get_contents('php://input'), true);
    
    if (empty($data['tool_id']) || empty($data['training_url'])) {
        response(['error' => 'Tool ID and training URL required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("INSERT INTO trainings (tool_id, title, description, training_url, provider) 
                         VALUES (:tool_id, :title, :description, :training_url, :provider)");
    
    $stmt->execute([
        ':tool_id' => $data['tool_id'],
        ':title' => $data['title'] ?? 'Training',
        ':description' => $data['description'] ?? '',
        ':training_url' => $data['training_url'],
        ':provider' => $data['provider'] ?? ''
    ]);
    
    response(['success' => true, 'message' => 'Training added', 'id' => $db->lastInsertId()]);
}

function deleteTool($id) {
    checkAuth();
    
    if (!$id) {
        response(['error' => 'ID required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("DELETE FROM tools WHERE id = :id");
    $stmt->execute([':id' => $id]);
    
    response(['success' => true, 'message' => 'Tool deleted']);
}

function deleteCategory($id) {
    checkAuth();
    
    if (!$id) {
        response(['error' => 'ID required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("DELETE FROM categories WHERE id = :id");
    $stmt->execute([':id' => $id]);
    
    response(['success' => true, 'message' => 'Category deleted']);
}

function deletePrompt($id) {
    checkAuth();
    
    if (!$id) {
        response(['error' => 'ID required'], 400);
    }
    
    $db = getDB();
    $stmt = $db->prepare("DELETE FROM prompts WHERE id = :id");
    $stmt->execute([':id' => $id]);
    
    response(['success' => true, 'message' => 'Prompt deleted']);
}

function trackToolView($toolId) {
    if (!$toolId) return;
    
    $db = getDB();
    $db->query("CALL sp_increment_tool_view($toolId)");
    response(['success' => true]);
}

function trackToolClick($toolId) {
    if (!$toolId) return;
    
    $db = getDB();
    $db->query("CALL sp_increment_tool_click($toolId)");
    response(['success' => true]);
}

function trackVisit() {
    $db = getDB();
    
    // Check if today's record exists
    $stmt = $db->prepare("SELECT * FROM site_stats WHERE stat_date = CURDATE()");
    $stmt->execute();
    $today = $stmt->fetch();
    
    if ($today) {
        // Update existing record
        $db->exec("UPDATE site_stats SET 
                  total_visits = total_visits + 1,
                  unique_visitors = unique_visitors + 1,
                  online_users = " . rand(2, 15) . "
                  WHERE stat_date = CURDATE()");
    } else {
        // Create new record
        $db->exec("INSERT INTO site_stats (stat_date, total_visits, unique_visitors, online_users) 
                  VALUES (CURDATE(), 1, 1, " . rand(2, 10) . ")");
    }
    
    response(['success' => true]);
}

// ========== HELPER FUNCTIONS ==========

function checkAuth() {
    session_start();
    if (!isset($_SESSION['admin_logged_in']) || $_SESSION['admin_logged_in'] !== true) {
        response(['error' => 'Unauthorized'], 401);
    }
}

function response($data, $status = 200) {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

function slugify($text) {
    $text = preg_replace('~[^\pL\d]+~u', '-', $text);
    $text = iconv('utf-8', 'us-ascii//TRANSLIT', $text);
    $text = preg_replace('~[^-\w]+~', '', $text);
    $text = trim($text, '-');
    $text = preg_replace('~-+~', '-', $text);
    $text = strtolower($text);
    return empty($text) ? 'n-a' : $text;
}
