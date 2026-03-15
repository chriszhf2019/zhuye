import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || '';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || '';

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export interface Project {
  id: string;
  name: string;
  slug: string;
  type: 'web' | 'mobile' | 'article';
  status: 'draft' | 'beta' | 'published' | 'hidden';
  views: number;
  useful_count: number;
  cheers_count: number;
  featured: boolean;
  tags: string[];
  cover_image: string | null;
  excerpt: string;
  content: string;
  seo_title: string;
  seo_description: string;
  created_at: string;
  updated_at: string;
}

export interface Interaction {
  id: string;
  project_id: string;
  type: 'view' | 'useful' | 'cheer';
  user_ip: string;
  user_agent: string;
  created_at: string;
}

export interface IPLog {
  id: string;
  ip_address: string;
  action_count: number;
  suspicious: boolean;
  blocked: boolean;
  country: string;
  city: string;
  created_at: string;
  updated_at: string;
}

export interface Tag {
  id: string;
  name: string;
  color: string;
  usage_count: number;
  created_at: string;
  updated_at: string;
}

export interface Article {
  id: string;
  title: string;
  slug: string;
  content: string;
  excerpt: string;
  cover_image: string | null;
  status: 'draft' | 'beta' | 'published' | 'hidden';
  tags: string[];
  seo_title: string;
  seo_description: string;
  created_at: string;
  updated_at: string;
}

export interface Webhook {
  id: string;
  name: string;
  url: string;
  event_types: string[];
  enabled: boolean;
  last_triggered_at: string;
  trigger_count: number;
  created_at: string;
  updated_at: string;
}

export interface SystemSetting {
  id: string;
  key: string;
  value: string;
  description: string;
  created_at: string;
  updated_at: string;
}

export interface Admin {
  id: string;
  email: string;
  password_hash: string;
  name: string;
  role: string;
  last_login_at: string;
  created_at: string;
  updated_at: string;
}

export async function getProjects() {
  const { data, error } = await supabase
    .from('projects')
    .select('*')
    .order('created_at', { ascending: false });

  if (error) {
    console.error('Error fetching projects:', error);
    return [];
  }

  return data || [];
}

export async function getProjectById(id: string) {
  const { data, error } = await supabase
    .from('projects')
    .select('*')
    .eq('id', id)
    .single();

  if (error) {
    console.error('Error fetching project:', error);
    return null;
  }

  return data;
}

export async function createProject(project: Omit<Project, 'id' | 'created_at' | 'updated_at'>) {
  const { data, error } = await supabase
    .from('projects')
    .insert({
      ...project,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error creating project:', error);
    return null;
  }

  return data;
}

export async function updateProject(id: string, updates: Partial<Project>) {
  const { data, error } = await supabase
    .from('projects')
    .update(updates)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    console.error('Error updating project:', error);
    return null;
  }

  return data;
}

export async function deleteProject(id: string) {
  const { error } = await supabase
    .from('projects')
    .delete()
    .eq('id', id);

  if (error) {
    console.error('Error deleting project:', error);
    return false;
  }

  return true;
}

export async function getInteractions(projectId: string) {
  const { data, error } = await supabase
    .from('interactions')
    .select('*')
    .eq('project_id', projectId)
    .order('created_at', { ascending: false });

  if (error) {
    console.error('Error fetching interactions:', error);
    return [];
  }

  return data || [];
}

export async function recordInteraction(interaction: Omit<Interaction, 'id' | 'created_at'>) {
  const { data, error } = await supabase
    .from('interactions')
    .insert({
      ...interaction,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error recording interaction:', error);
    return null;
  }

  return data;
}

export async function getIPLogs(limit: number = 100) {
  const { data, error } = await supabase
    .from('ip_logs')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(limit);

  if (error) {
    console.error('Error fetching IP logs:', error);
    return [];
  }

  return data || [];
}

export async function getTags() {
  const { data, error } = await supabase
    .from('tags')
    .select('*')
    .order('usage_count', { ascending: false });

  if (error) {
    console.error('Error fetching tags:', error);
    return [];
  }

  return data || [];
}

export async function getArticles() {
  const { data, error } = await supabase
    .from('articles')
    .select('*')
    .order('created_at', { ascending: false });

  if (error) {
    console.error('Error fetching articles:', error);
    return [];
  }

  return data || [];
}

export async function getArticleById(id: string) {
  const { data, error } = await supabase
    .from('articles')
    .select('*')
    .eq('id', id)
    .single();

  if (error) {
    console.error('Error fetching article:', error);
    return null;
  }

  return data;
}

export async function createArticle(article: Omit<Article, 'id' | 'created_at' | 'updated_at'>) {
  const { data, error } = await supabase
    .from('articles')
    .insert({
      ...article,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error creating article:', error);
    return null;
  }

  return data;
}

export async function updateArticle(id: string, updates: Partial<Article>) {
  const { data, error } = await supabase
    .from('articles')
    .update(updates)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    console.error('Error updating article:', error);
    return null;
  }

  return data;
}

export async function deleteArticle(id: string) {
  const { error } = await supabase
    .from('articles')
    .delete()
    .eq('id', id);

  if (error) {
    console.error('Error deleting article:', error);
    return false;
  }

  return true;
}

export async function getWebhooks() {
  const { data, error } = await supabase
    .from('webhooks')
    .select('*')
    .order('created_at', { ascending: false });

  if (error) {
    console.error('Error fetching webhooks:', error);
    return [];
  }

  return data || [];
}

export async function createWebhook(webhook: Omit<Webhook, 'id' | 'created_at' | 'updated_at'>) {
  const { data, error } = await supabase
    .from('webhooks')
    .insert({
      ...webhook,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error creating webhook:', error);
    return null;
  }

  return data;
}

export async function updateWebhook(id: string, updates: Partial<Webhook>) {
  const { data, error } = await supabase
    .from('webhooks')
    .update(updates)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    console.error('Error updating webhook:', error);
    return null;
  }

  return data;
}

export async function deleteWebhook(id: string) {
  const { error } = await supabase
    .from('webhooks')
    .delete()
    .eq('id', id);

  if (error) {
    console.error('Error deleting webhook:', error);
    return false;
  }

  return true;
}

export async function getSystemSettings() {
  const { data, error } = await supabase
    .from('system_settings')
    .select('*');

  if (error) {
    console.error('Error fetching system settings:', error);
    return {};
  }

  const settings: Record<string, string> = {};
  data?.forEach((setting: SystemSetting) => {
    settings[setting.key] = setting.value;
  });

  return settings;
}

export async function updateSystemSetting(key: string, value: string) {
  const { data, error } = await supabase
    .from('system_settings')
    .upsert({
      key,
      value,
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error updating system setting:', error);
    return null;
  }

  return data;
}

export async function getAdmins() {
  const { data, error } = await supabase
    .from('admins')
    .select('*')
    .order('last_login_at', { ascending: false });

  if (error) {
    console.error('Error fetching admins:', error);
    return [];
  }

  return data || [];
}

export async function createAdmin(admin: Omit<Admin, 'id' | 'created_at' | 'updated_at'>) {
  const { data, error } = await supabase
    .from('admins')
    .insert({
      ...admin,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error creating admin:', error);
    return null;
  }

  return data;
}

export async function checkAdminExists(email: string) {
  const { data, error } = await supabase
    .from('admins')
    .select('email')
    .eq('email', email)
    .single();

  if (error) {
    console.error('Error checking admin:', error);
    return false;
  }

  return !!data;
}

export async function createIPLog(log: Omit<IPLog, 'id' | 'created_at' | 'updated_at'>) {
  const { data, error } = await supabase
    .from('ip_logs')
    .insert({
      ...log,
      id: crypto.randomUUID(),
      created_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .select()
    .single();

  if (error) {
    console.error('Error creating IP log:', error);
    return null;
  }

  return data;
}

export async function blockIP(ipLogId: string) {
  const { error } = await supabase
    .from('ip_logs')
    .update({
      blocked: true,
      updated_at: new Date().toISOString(),
    })
    .eq('id', ipLogId)
    .select()
    .single();

  if (error) {
    console.error('Error blocking IP:', error);
    return false;
  }

  return true;
}

export async function unblockIP(ipLogId: string) {
  const { error } = await supabase
    .from('ip_logs')
    .update({
      blocked: false,
      updated_at: new Date().toISOString(),
    })
    .eq('id', ipLogId)
    .select()
    .single();

  if (error) {
    console.error('Error unblocking IP:', error);
    return false;
  }

  return true;
}

export async function markIPSuspicious(ipLogId: string) {
  const { error } = await supabase
    .from('ip_logs')
    .update({
      suspicious: true,
      updated_at: new Date().toISOString(),
    })
    .eq('id', ipLogId)
    .select()
    .single();

  if (error) {
    console.error('Error marking IP as suspicious:', error);
    return false;
  }

  return true;
}

export async function getProjectStats() {
  const { data, error } = await supabase
    .from('projects')
    .select('views, useful_count, cheers_count');

  if (error) {
    console.error('Error fetching project stats:', error);
    return { views: 0, useful_count: 0, cheers_count: 0 };
  }

  const totalViews = data?.reduce((sum, project) => sum + (project.views || 0), 0) || 0;
  const totalUseful = data?.reduce((sum, project) => sum + (project.useful_count || 0), 0) || 0;
  const totalCheers = data?.reduce((sum, project) => sum + (project.cheers_count || 0), 0) || 0;

  return {
    totalViews,
    totalUseful,
    totalCheers,
    projectCount: data?.length || 0,
  };
}
