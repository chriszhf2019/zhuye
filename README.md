# VeloLabs.top

A modern, minimalistic personal website built with Next.js, TypeScript, and Tailwind CSS, featuring a dark/light mode toggle and smooth animations.

## 🎨 Design Features

- **Minimalist Design**: Clean layout with generous whitespace
- **Bento Grid Layout**: Card-based content organization
- **Lab Aesthetic**: Subtle neon effects, grid lines, and monospace fonts
- **Responsive Design**: Perfect display on mobile and desktop
- **Dark/Light Mode**: Seamless theme switching
- **Smooth Animations**: Powered by Framer Motion
- **Interactive Statistics**: Real-time user engagement tracking (views, useful, cheers)

## 🚀 Tech Stack

- **Framework**: Next.js 15 (App Router)
- **Language**: TypeScript
- **Styling**: Tailwind CSS
- **Animations**: Framer Motion
- **Icons**: Lucide React
- **Theme**: next-themes
- **Database**: Supabase (PostgreSQL)
- **Deployment**: Tencent CloudBase Static Hosting

## 🌐 Live Deployment

**Website**: https://cloud1-4g3brghi26875103-1392790525.tcloudbaseapp.com/

### CloudBase Resources
- **Environment**: cloud1-4g3brghi26875103
- **Region**: ap-shanghai
- **Static Hosting**: Active
- **Package**: 个人版 (Personal)

### Supabase Integration
- **Project**: qsryjfngfgluzfsccggo.supabase.co
- **Tables**: project_stats, admin_users, admin_logs
- **Realtime**: Enabled

## 📁 Project Structure

```
src/
├── app/
│   ├── layout.tsx          # Root layout with theme provider
│   ├── page.tsx            # Home page
│   ├── admin/page.tsx      # Admin dashboard
│   └── globals.css         # Global styles and theme variables
├── components/
│   ├── navbar.tsx          # Navigation bar with admin access
│   ├── hero-section.tsx    # Hero section with animations
│   ├── unified-showcase.tsx # Unified 3-column layout
│   ├── footer.tsx          # Simplified footer
│   ├── admin/
│   │   ├── login-modal.tsx     # Admin login modal
│   │   └── change-password-modal.tsx # Password change modal
│   ├── theme-provider.tsx  # Theme context provider
│   └── theme-toggle.tsx    # Dark/light mode toggle
└── lib/
    ├── utils.ts            # Utility functions
    ├── supabase.ts        # Supabase client and functions
    └── admin.ts           # Admin authentication and management
```

## 🎯 Key Sections

### 1. Navigation Bar
- Logo with VeloLabs branding
- Admin access (login/dashboard)
- Dark/light mode toggle
- GitHub link

### 2. Hero Section
- Concise branding
- Motivational slogan
- Minimalist design

### 3. Unified Showcase (3-Column Layout)
- **Web Applications**: Online tools and utilities
- **Mini-programs & Apps**: Mobile applications
- **Knowledge Base**: Technical articles and tutorials

### 4. Interactive Features
- **View Counter**: Track page/app visits
- **Useful**: User appreciation (ThumbsUp)
- **Cheers**: Emotional support (Rocket)
- **Particle Effects**: Micro-interactions on engagement

### 5. Admin Dashboard
- **Login System**: Secure admin authentication
- **Data Overview**: Statistics dashboard
- **Password Management**: Change password functionality
- **Activity Logs**: Admin operation tracking

## 🔐 Admin System

### Default Credentials
- **Email**: admin@velolabs.top
- **Password**: admin123
- **Username**: admin

**⚠️ Important**: Change default password after first login!

### Admin Features
- View all project statistics
- Track user engagement metrics
- Monitor admin activities
- Change account password

## 🎨 Color Scheme

### Dark Mode (Default)
- Background: `#050505`
- Card: `#121212`
- Primary: `#3b82f6` (Tech Blue)
- Border: `#1f2937`

### Light Mode
- Background: `#f8fafc`
- Card: `#ffffff`
- Primary: `#3b82f6`
- Border: `#e2e8f0`

## 🚀 Getting Started

### Installation

```bash
npm install
```

### Development

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

### Build

```bash
npm run build
```

### Production

```bash
npm start
```

## 📝 Customization

### Adding New Projects

Edit `src/components/unified-showcase.tsx`:

```typescript
// Web Apps
{
  id: "app-unique-id",
  name: "Your App Name",
  description: "App description",
  icon: YourIconComponent,
  link: "/your-app-url",
  stats: { views: 0, useful: 0, cheers: 0 }
}

// Mobile Apps
{
  id: "app-unique-id",
  name: "Your App",
  description: "App description",
  type: "Mini-program",
  icon: Smartphone,
  color: "bg-blue-500",
  qrCode: "/qr-code-url",
  stats: { views: 0, useful: 0, cheers: 0 }
}

// Knowledge Base
{
  id: "article-unique-id",
  title: "Article Title",
  excerpt: "Article excerpt",
  category: "React",
  categoryColor: "bg-blue-500/10 text-blue-500",
  readTime: "8 min",
  stats: { views: 0, useful: 0, cheers: 0 }
}
```

### Customizing Colors

Edit `src/app/globals.css` to modify the color scheme:

```css
:root {
  --background: 248 250 252;
  --primary: 59 130 246;
  /* ... other variables */
}

.dark {
  --background: 5 5 5;
  --primary: 59 130 246;
  /* ... other variables */
}
```

## 🔧 Features

### Responsive Breakpoints
- Mobile: < 640px
- Tablet: 640px - 1024px
- Desktop: > 1024px

### Animation Timing
- Hero section: 0.6s
- Cards: 0.4s with 0.05s stagger
- Hover effects: 0.2s smooth transitions

### Interactive Features
- Real-time statistics updates
- Particle effects on engagement
- Local storage for user interactions
- Anti-spam protection

## 📱 Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## 🛡️ Security

- Environment variables for sensitive data
- Password hashing (SHA-256)
- Admin authentication
- Activity logging
- Local storage session management

## 📚 Documentation

- [ADMIN_GUIDE.md](./ADMIN_GUIDE.md) - Admin system guide
- [IMPLEMENTATION_GUIDE.md](./IMPLEMENTATION_GUIDE.md) - Implementation details
- [DEPLOYMENT_STEPS.md](./DEPLOYMENT_STEPS.md) - Deployment options

## 📄 License

MIT License - feel free to use this project for your own website!

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📧 Contact

For questions or feedback, reach out at contact@velolabs.top

---

**Built with ❤️ for innovation and experimentation**
