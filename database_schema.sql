-- =====================================================
-- AI ARSENAL - MySQL Database Schema
-- =====================================================

-- Drop tables if exist (for clean install)
DROP TABLE IF EXISTS `prompts`;
DROP TABLE IF EXISTS `videos`;
DROP TABLE IF EXISTS `trainings`;
DROP TABLE IF EXISTS `tools`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `site_stats`;
DROP TABLE IF EXISTS `admin_users`;

-- =====================================================
-- CATEGORIES TABLE
-- =====================================================
CREATE TABLE `categories` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `slug` VARCHAR(100) UNIQUE NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `icon` VARCHAR(10) DEFAULT '🔧',
  `css_class` VARCHAR(100),
  `sort_order` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TOOLS TABLE
-- =====================================================
CREATE TABLE `tools` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `slug` VARCHAR(100) UNIQUE NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `category_id` INT NOT NULL,
  `price_type` ENUM('free', 'paid', 'limited') DEFAULT 'limited',
  `url` VARCHAR(500) NOT NULL,
  `icon` VARCHAR(10) DEFAULT '🤖',
  `description` TEXT,
  `is_active` TINYINT(1) DEFAULT 1,
  `view_count` INT DEFAULT 0,
  `click_count` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE CASCADE,
  INDEX `idx_category` (`category_id`),
  INDEX `idx_price` (`price_type`),
  INDEX `idx_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- PROMPTS TABLE
-- =====================================================
CREATE TABLE `prompts` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `tool_id` INT NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `prompt_text` TEXT NOT NULL,
  `sort_order` INT DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`tool_id`) REFERENCES `tools`(`id`) ON DELETE CASCADE,
  INDEX `idx_tool` (`tool_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- VIDEOS TABLE
-- =====================================================
CREATE TABLE `videos` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `tool_id` INT NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `description` TEXT,
  `video_url` VARCHAR(500) NOT NULL,
  `sort_order` INT DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`tool_id`) REFERENCES `tools`(`id`) ON DELETE CASCADE,
  INDEX `idx_tool` (`tool_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TRAININGS TABLE
-- =====================================================
CREATE TABLE `trainings` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `tool_id` INT NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `description` TEXT,
  `training_url` VARCHAR(500) NOT NULL,
  `provider` VARCHAR(100),
  `is_free` TINYINT(1) DEFAULT 0,
  `sort_order` INT DEFAULT 0,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`tool_id`) REFERENCES `tools`(`id`) ON DELETE CASCADE,
  INDEX `idx_tool` (`tool_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- SITE STATS TABLE
-- =====================================================
CREATE TABLE `site_stats` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `stat_date` DATE NOT NULL UNIQUE,
  `total_visits` INT DEFAULT 0,
  `unique_visitors` INT DEFAULT 0,
  `page_views` INT DEFAULT 0,
  `online_users` INT DEFAULT 0,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_date` (`stat_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- ADMIN USERS TABLE
-- =====================================================
CREATE TABLE `admin_users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(100) UNIQUE NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255),
  `full_name` VARCHAR(255),
  `is_active` TINYINT(1) DEFAULT 1,
  `last_login` TIMESTAMP NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- INITIAL DATA - CATEGORIES
-- =====================================================
INSERT INTO `categories` (`slug`, `name`, `icon`, `css_class`, `sort_order`) VALUES
('yazi', 'Yazı & Metin', '✍️', 'cat-yazi', 1),
('resim', 'Resim & Görsel', '🎨', 'cat-resim', 2),
('video', 'Video', '🎬', 'cat-video', 3),
('ses', 'Ses & Müzik', '🎵', 'cat-ses', 4),
('ceviri', 'Çeviri', '🌍', 'cat-ceviri', 5),
('dil', 'Dil İşleme', '🧠', 'cat-dil', 6),
('diger', 'Diğer', '🔧', 'cat-diger', 7);

-- =====================================================
-- INITIAL DATA - TOOLS
-- =====================================================
INSERT INTO `tools` (`slug`, `name`, `category_id`, `price_type`, `url`, `icon`, `description`) VALUES
-- Yazı & Metin
('chatgpt', 'ChatGPT', 1, 'limited', 'https://chat.openai.com', '💬', 'OpenAI tarafından geliştirilen, metin tabanlı konuşma yapay zekası.'),
('claude', 'Claude', 1, 'limited', 'https://claude.ai', '🤖', 'Anthropic\'in güçlü ve güvenli yapay zeka asistanı.'),
('gemini', 'Gemini', 1, 'limited', 'https://gemini.google.com', '✨', 'Google\'ın çok modlu yapay zeka asistanı.'),
('copilot', 'GitHub Copilot', 1, 'paid', 'https://github.com/features/copilot', '👨‍💻', 'Kodlama sürecini hızlandıran AI kod asistanı.'),
('jasper', 'Jasper AI', 1, 'paid', 'https://www.jasper.ai', '📝', 'Pazarlama ve içerik üretimi için AI yazı asistanı.'),
('grammarly', 'Grammarly', 1, 'limited', 'https://www.grammarly.com', '📖', 'Yazım hatalarını düzelten ve stil önerileri sunan AI.'),

-- Resim & Görsel
('midjourney', 'Midjourney', 2, 'paid', 'https://www.midjourney.com', '🖼️', 'Metin ile görsel oluşturan güçlü AI sanat aracı.'),
('dalle', 'DALL·E 3', 2, 'limited', 'https://openai.com/dall-e-3', '🎭', 'OpenAI\'nin ileri düzey görsel üretim sistemi.'),
('stable', 'Stable Diffusion', 2, 'free', 'https://stability.ai', '🌅', 'Açık kaynak, ücretsiz görsel üretim modeli.'),
('adobe-ff', 'Adobe Firefly', 2, 'limited', 'https://firefly.adobe.com', '🔥', 'Adobe\'nin kreatif profesyoneller için AI görsel aracı.'),
('canva-ai', 'Canva AI', 2, 'limited', 'https://www.canva.com', '🎪', 'Tasarım platformuna entegre AI görsel araçları.'),

-- Video
('runway', 'Runway ML', 3, 'limited', 'https://runwayml.com', '🎥', 'Video düzenleme ve üretimi için yaratıcı AI araçları.'),
('sora', 'Sora', 3, 'paid', 'https://sora.com', '🎞️', 'OpenAI\'nin metin ile video oluşturan modeli.'),
('synthesia', 'Synthesia', 3, 'paid', 'https://www.synthesia.io', '👤', 'AI avatarlarla video üretim platformu.'),
('heygen', 'HeyGen', 3, 'limited', 'https://www.heygen.com', '🎙️', 'Konuşan avatar ve video çeviri platformu.'),

-- Ses & Müzik
('eleven', 'ElevenLabs', 4, 'limited', 'https://elevenlabs.io', '🔊', 'Doğal sesi taklit eden ileri düzey metin-ses dönüştürücü.'),
('mubert', 'Mubert', 4, 'limited', 'https://mubert.com', '🎶', 'AI ile özel müzik üretim platformu.'),
('suno', 'Suno AI', 4, 'limited', 'https://suno.com', '🎤', 'Şarkı sözleri ile tam şarkı üreten AI müzik aracı.'),
('whisper', 'Whisper', 4, 'free', 'https://openai.com/whisper', '🗣️', 'OpenAI\'nin açık kaynak ses-metin dönüştürme modeli.'),

-- Çeviri
('deepl', 'DeepL', 5, 'limited', 'https://www.deepl.com', '🌐', 'Nüanslı ve doğru çevirisiyle öne çıkan AI çeviri aracı.'),
('google-translate', 'Google Translate', 5, 'free', 'https://translate.google.com', '🔤', 'Dünyanın en yaygın kullanılan ücretsiz AI çeviri servisi.'),

-- Dil İşleme
('spacy', 'spaCy', 6, 'free', 'https://spacy.io', '🧩', 'Endüstriyel düzeyde doğal dil işleme Python kütüphanesi.'),
('hugging', 'Hugging Face', 6, 'free', 'https://huggingface.co', '🤗', 'NLP modelleri için açık platform ve model merkezi.'),

-- Diğer
('notion-ai', 'Notion AI', 7, 'paid', 'https://www.notion.so/product/ai', '📓', 'Notion\'a entegre, not ve proje yönetimi AI asistanı.'),
('perplexity', 'Perplexity AI', 7, 'limited', 'https://www.perplexity.ai', '🔭', 'Kaynak gösteren, araştırma odaklı AI arama motoru.'),
('gamma', 'Gamma App', 7, 'limited', 'https://gamma.app', '📊', 'Sunum ve belge oluşturmak için AI destekli platform.'),
('tome', 'Tome', 7, 'limited', 'https://tome.app', '📋', 'AI ile hızlı sunum ve hikaye anlatımı platformu.');

-- =====================================================
-- INITIAL DATA - PROMPTS
-- =====================================================
INSERT INTO `prompts` (`tool_id`, `title`, `prompt_text`, `sort_order`) VALUES
(1, 'Makale Yazma', 'Sen deneyimli bir içerik yazarısın. [KONU] hakkında 1000 kelimelik SEO dostu, okuyucu ilgisini çekecek, giriş-gelişme-sonuç bölümlü bir makale yaz. Başlık dahil 5 alt başlık kullan.', 1),
(1, 'E-posta Taslağı', '[KONU] hakkında [ALICI] kişisine profesyonel, nazik ve ikna edici bir e-posta yaz. Ton: resmi ama samimi. Max 200 kelime.', 2),
(1, 'Sosyal Medya İçeriği', '[ÜRÜN/HİZMET] için Instagram carousel post metni yaz. 10 slayt, her slayt için başlık ve kısa açıklama. Emoji kullan, viral olsun.', 3),
(2, 'Kod İnceleme', 'Aşağıdaki kodu incele ve şunları yap: 1) Hataları listele 2) Performans iyileştirme öner 3) Okunabilirlik için refactor et. Kod: [KOD]', 1),
(2, 'Dokümantasyon Yazma', 'Bu fonksiyon için kapsamlı dokümantasyon yaz: parametreler, dönüş değeri, kullanım örnekleri, edge case\'ler. [FONKSİYON]', 2),
(7, 'Portre Fotoğraf', 'Cinematic portrait of [SUBJECT], golden hour lighting, shallow depth of field, 85mm lens, bokeh background, professional photography, 8k --ar 3:4 --v 6', 1),
(7, 'Manzara', 'Breathtaking landscape of [YER], aerial view, dramatic sky, volumetric light, ultra-realistic, National Geographic style, --ar 16:9 --v 6 --q 2', 2),
(7, 'İllüstrasyon', 'Whimsical illustration of [KONU], vibrant colors, flat design, modern minimal, vector style, Behance trending --ar 1:1 --v 6', 3),
(8, 'Logo Tasarım', 'Minimalist logo for [ŞİRKET ADI] company in [SEKTÖR], clean design, vector style, white background, professional', 1),
(8, 'Karakter Tasarım', '3D character design, [AÇIKLAMA], Pixar style, cute, highly detailed, studio lighting, white background', 2),
(15, 'Hikaye Anlatımı', '[METİN] → Bu metni dramatik, sıcak, merak uyandırıcı bir hikaye anlatıcı sesiyle oku. Tempo: orta. Duraklamalar doğal olsun.', 1),
(15, 'Podcast İntrası', '[PODCAST ADI] için 30 saniyelik enerji dolu, profesyonel intro ses kaydı oluştur. Ton: heyecanlı ve davetkar.', 2),
(19, 'Teknik Çeviri', '[METİN] metnini [KAYNAK DİL]\'den [HEDEF DİL]\'e çevir. Teknik terminoloji korunsun, okuyucu kitlesi: profesyoneller.', 1),
(19, 'Website Çevirisi', 'Bu web sitesi metnini [DİL]\'e çevir: [METİN]. SEO değerlerini koru, doğal ve akıcı olsun.', 2),
(3, 'Veri Analizi', 'Aşağıdaki veriyi analiz et: [VERİ]. Bana şunları söyle: 1) Öne çıkan trendler 2) Anomaliler 3) Öneriler 4) Görsel sunum önerileri', 1),
(17, 'Şarkı Oluştur', '[KONU] hakkında [TÜR] türünde, [DUYGU] hissettiren, Türkçe sözlü bir şarkı oluştur. Nakarat 4 satır, kıta 8 satır olsun.', 1);

-- =====================================================
-- INITIAL DATA - VIDEOS
-- =====================================================
INSERT INTO `videos` (`tool_id`, `title`, `description`, `video_url`) VALUES
(1, 'ChatGPT Başlangıç Rehberi', 'ChatGPT\'yi sıfırdan öğrenin', 'https://www.youtube.com/watch?v=oc1szT5FSmQ'),
(1, 'ChatGPT İleri Prompt Teknikleri', 'Profesyonel prompt yazma', 'https://www.youtube.com/watch?v=jC4v5AS4RIM'),
(7, 'Midjourney v6 Tutorial', 'Prompt yazma teknikleri', 'https://www.youtube.com/watch?v=gLCwMkKbIkQ'),
(7, 'Midjourney İleri Seviye', 'Parametreler ve ayarlar', 'https://www.youtube.com/watch?v=dhpd1c99IhY'),
(2, 'Claude AI İnceleme 2024', 'Claude\'un güçlü yönleri', 'https://www.youtube.com/watch?v=wa3nnHK2HZA'),
(15, 'ElevenLabs Ses Klonlama', 'Sesini AI ile klonla', 'https://www.youtube.com/watch?v=1VFUwuFMNUk'),
(12, 'Runway AI Video Tutorial', 'Video düzenleme ve üretimi', 'https://www.youtube.com/watch?v=nByslCe7MHo'),
(19, 'DeepL vs Google Translate', 'Hangisi daha iyi?', 'https://www.youtube.com/watch?v=aNZOFhKD0sY');

-- =====================================================
-- INITIAL DATA - TRAININGS
-- =====================================================
INSERT INTO `trainings` (`tool_id`, `title`, `description`, `training_url`, `provider`, `is_free`) VALUES
(1, 'ChatGPT ve Yapay Zeka Kursu', 'Udemy - Türkçe', 'https://www.udemy.com/course/chatgpt/', 'Udemy', 0),
(1, 'Prompt Engineering Guide', 'OpenAI Resmi Dokümantasyon', 'https://platform.openai.com/docs/guides/prompt-engineering', 'OpenAI', 1),
(1, 'ChatGPT API Kursu', 'API kullanımı ve entegrasyon', 'https://www.udemy.com/course/chatgpt-api/', 'Udemy', 0),
(7, 'Midjourney Resmi Dokümantasyon', 'Resmi kılavuz', 'https://docs.midjourney.com/', 'Midjourney', 1),
(7, 'AI Art Mastery Kursu', 'Kapsamlı AI sanat eğitimi', 'https://www.udemy.com/course/ai-art-generation/', 'Udemy', 0),
(2, 'Anthropic Dokümantasyon', 'Claude kullanım rehberi', 'https://docs.anthropic.com/', 'Anthropic', 1),
(15, 'ElevenLabs Resmi Kılavuz', 'Ses klonlama ve TTS', 'https://elevenlabs.io/docs/', 'ElevenLabs', 1),
(22, 'Hugging Face NLP Kursu', 'Ücretsiz NLP eğitimi', 'https://huggingface.co/learn/nlp-course/', 'Hugging Face', 1),
(19, 'DeepL Pro Kullanım Kılavuzu', 'Profesyonel çeviri teknikleri', 'https://www.deepl.com/docs/', 'DeepL', 1);

-- =====================================================
-- INITIAL DATA - ADMIN USER
-- =====================================================
-- Password: Admin123** (hashed with bcrypt)
-- Note: In production, use proper password hashing like bcrypt, argon2, etc.
INSERT INTO `admin_users` (`username`, `password`, `email`, `full_name`) VALUES
('Admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@aiarsenal.com', 'Administrator');

-- =====================================================
-- INITIAL DATA - SITE STATS
-- =====================================================
INSERT INTO `site_stats` (`stat_date`, `total_visits`, `unique_visitors`, `online_users`) VALUES
(CURDATE(), 0, 0, 0);

-- =====================================================
-- CREATE VIEWS FOR EASY QUERYING
-- =====================================================

-- View: Tools with category information
CREATE OR REPLACE VIEW `v_tools_with_category` AS
SELECT 
  t.id,
  t.slug,
  t.name,
  t.category_id,
  c.name AS category_name,
  c.slug AS category_slug,
  c.icon AS category_icon,
  t.price_type,
  t.url,
  t.icon,
  t.description,
  t.is_active,
  t.view_count,
  t.click_count,
  t.created_at,
  t.updated_at
FROM tools t
INNER JOIN categories c ON t.category_id = c.id
ORDER BY c.sort_order, t.name;

-- View: Tools with stats
CREATE OR REPLACE VIEW `v_tools_stats` AS
SELECT 
  t.id,
  t.name,
  t.category_id,
  c.name AS category_name,
  COUNT(DISTINCT p.id) AS prompt_count,
  COUNT(DISTINCT v.id) AS video_count,
  COUNT(DISTINCT tr.id) AS training_count,
  t.view_count,
  t.click_count
FROM tools t
INNER JOIN categories c ON t.category_id = c.id
LEFT JOIN prompts p ON t.id = p.tool_id AND p.is_active = 1
LEFT JOIN videos v ON t.id = v.tool_id AND v.is_active = 1
LEFT JOIN trainings tr ON t.id = tr.tool_id AND tr.is_active = 1
WHERE t.is_active = 1
GROUP BY t.id, t.name, t.category_id, c.name, t.view_count, t.click_count;

-- =====================================================
-- STORED PROCEDURES
-- =====================================================

-- Procedure: Update tool view count
DELIMITER $$
CREATE PROCEDURE sp_increment_tool_view(IN p_tool_id INT)
BEGIN
  UPDATE tools SET view_count = view_count + 1 WHERE id = p_tool_id;
END$$
DELIMITER ;

-- Procedure: Update tool click count
DELIMITER $$
CREATE PROCEDURE sp_increment_tool_click(IN p_tool_id INT)
BEGIN
  UPDATE tools SET click_count = click_count + 1 WHERE id = p_tool_id;
END$$
DELIMITER ;

-- Procedure: Get dashboard stats
DELIMITER $$
CREATE PROCEDURE sp_get_dashboard_stats()
BEGIN
  SELECT 
    (SELECT COUNT(*) FROM tools WHERE is_active = 1) AS total_tools,
    (SELECT COUNT(*) FROM categories) AS total_categories,
    (SELECT COUNT(*) FROM prompts WHERE is_active = 1) AS total_prompts,
    (SELECT COUNT(*) FROM videos WHERE is_active = 1) AS total_videos,
    (SELECT COUNT(*) FROM trainings WHERE is_active = 1) AS total_trainings,
    (SELECT SUM(view_count) FROM tools) AS total_views,
    (SELECT SUM(click_count) FROM tools) AS total_clicks,
    (SELECT total_visits FROM site_stats WHERE stat_date = CURDATE()) AS today_visits,
    (SELECT online_users FROM site_stats WHERE stat_date = CURDATE()) AS online_users;
END$$
DELIMITER ;

-- =====================================================
-- INDEXES FOR OPTIMIZATION
-- =====================================================
CREATE INDEX idx_tools_active ON tools(is_active);
CREATE INDEX idx_prompts_active ON prompts(is_active);
CREATE INDEX idx_videos_active ON videos(is_active);
CREATE INDEX idx_trainings_active ON trainings(is_active);

-- =====================================================
-- END OF SCHEMA
-- =====================================================
