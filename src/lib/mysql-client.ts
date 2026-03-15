import mysql from 'mysql2/promise';

const pool = mysql.createPool({
  host: process.env.DATABASE_HOST || 'localhost',
  port: parseInt(process.env.DATABASE_PORT || '3306'),
  user: process.env.DATABASE_USER || 'root',
  password: process.env.DATABASE_PASSWORD || '',
  database: process.env.DATABASE_NAME || 'velolabs',
  waitForConnections: true,
  connectionLimit: 10,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0,
});

export async function query(sql: string, params?: any[]) {
  const connection = await pool.getConnection();
  try {
    const [results] = await connection.query(sql, params);
    return results;
  } finally {
    connection.release();
  }
}

export async function execute(sql: string, params?: any[]) {
  return await query(sql, params);
}

export async function getProjects() {
  return await query('SELECT * FROM projects ORDER BY created_at DESC');
}

export async function getProjectById(id: number) {
  const [projects] = await query('SELECT * FROM projects WHERE id = ?', [id]);
  return projects[0];
}

export async function createProject(data: any) {
  const result = await query(
    'INSERT INTO projects (name, slug, description, cover_image, type, status, author_id) VALUES (?, ?, ?, ?, ?, ?)',
    [data.name, data.slug, data.description, data.cover_image, data.type, data.status, data.author_id]
  );
  return result.insertId;
}

export async function updateProject(id: number, data: any) {
  await query(
    'UPDATE projects SET name = ?, slug = ?, description = ?, cover_image = ?, type = ?, status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
    [data.name, data.slug, data.description, data.cover_image, data.type, data.status, id]
  );
}

export async function deleteProject(id: number) {
  await query('DELETE FROM projects WHERE id = ?', [id]);
}

export async function getArticles() {
  return await query('SELECT * FROM articles ORDER BY created_at DESC');
}

export async function getArticleById(id: number) {
  const [articles] = await query('SELECT * FROM articles WHERE id = ?', [id]);
  return articles[0];
}

export async function createArticle(data: any) {
  const result = await query(
    'INSERT INTO articles (title, slug, content, excerpt, cover_image, author_id, status, seo_title, seo_description) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    [data.title, data.slug, data.content, data.excerpt, data.cover_image, data.author_id, data.status, data.seo_title, data.seo_description]
  );
  return result.insertId;
}

export async function updateArticle(id: number, data: any) {
  await query(
    'UPDATE articles SET title = ?, slug = ?, content = ?, excerpt = ?, cover_image = ?, status = ?, seo_title = ?, seo_description = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
    [data.title, data.slug, data.content, data.excerpt, data.cover_image, data.status, data.seo_title, data.seo_description, id]
  );
}

export async function deleteArticle(id: number) {
  await query('DELETE FROM articles WHERE id = ?', [id]);
}

export async function getTags() {
  return await query('SELECT * FROM tags ORDER BY name ASC');
}

export async function createTag(data: any) {
  const result = await query(
    'INSERT INTO tags (name, color) VALUES (?, ?)',
    [data.name, data.color]
  );
  return result.insertId;
}

export async function updateTag(id: number, data: any) {
  await query(
    'UPDATE tags SET name = ?, color = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
    [data.name, data.color, id]
  );
}

export async function deleteTag(id: number) {
  await query('DELETE FROM tags WHERE id = ?', [id]);
}

export async function getInteractions(projectId?: number) {
  if (projectId) {
    return await query('SELECT * FROM interactions WHERE project_id = ?', [projectId]);
  }
  return await query('SELECT * FROM interactions ORDER BY created_at DESC');
}

export async function createInteraction(data: any) {
  const result = await query(
    'INSERT INTO interactions (project_id, user_id, type) VALUES (?, ?, ?)',
    [data.project_id, data.user_id, data.type]
  );
  return result.insertId;
}

export async function getIpLogs() {
  return await query('SELECT * FROM ip_logs ORDER BY last_activity DESC');
}

export async function createIpLog(data: any) {
  const result = await query(
    'INSERT INTO ip_logs (ip_address, country, city, action_count, suspicious, blocked) VALUES (?, ?, ?, ?, ?)',
    [data.ip_address, data.country, data.city, data.action_count, data.suspicious, data.blocked]
  );
  return result.insertId;
}

export async function updateIpLog(id: number, data: any) {
  await query(
    'UPDATE ip_logs SET action_count = ?, suspicious = ?, blocked = ?, last_activity = CURRENT_TIMESTAMP WHERE id = ?',
    [data.action_count, data.suspicious, data.blocked, id]
  );
}

export async function getProjectStats() {
  const [stats] = await query(`
    SELECT 
      COUNT(*) as total_projects,
      SUM(views) as total_views,
      SUM(useful_count) as total_useful,
      SUM(cheers_count) as total_cheers
    FROM projects
  `);
  return stats[0];
}

export async function getLeaderboard(limit: number = 5) {
  return await query(`
    SELECT id, name, slug, views, useful_count, cheers_count, type
    FROM projects
    WHERE status = 'published'
    ORDER BY views DESC
    LIMIT ?
  `, [limit]);
}

export default pool;
