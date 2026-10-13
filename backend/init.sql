CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS webpages (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    url TEXT NOT NULL,
    description TEXT DEFAULT '',
    icon VARCHAR(10) DEFAULT '🌐',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS user_webpages (
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    webpage_id INTEGER REFERENCES webpages(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, webpage_id)
);

-- 기본 계정은 여기서 만들지 않습니다.
-- admin 계정은 백엔드가 처음 시작할 때 생성합니다 (ADMIN_INITIAL_PASSWORD 또는 무작위 비밀번호, 첫 로그인 시 변경 강제).

-- Sample webpages
INSERT INTO webpages (name, url, description, icon) VALUES
('Google', 'https://www.google.com', '구글 검색 엔진', '🔍'),
('GitHub', 'https://github.com', '소스코드 저장소', '🐙'),
('Kubernetes Dashboard', 'http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/', '쿠버네티스 대시보드', '☸️'),
('Grafana', 'http://grafana.monitoring.svc:3000', '모니터링 대시보드', '📊'),
('Notion', 'https://notion.so', '문서 협업 툴', '📝')
ON CONFLICT DO NOTHING;
