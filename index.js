import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', redirect: '/dashboard' },
  { path: '/dashboard', name: 'dashboard', component: () => import('../views/DashboardView.vue'), meta: { title: '监控面板' } },
  { path: '/simulate', name: 'simulate', component: () => import('../views/SimulateView.vue'), meta: { title: '仿真模拟' } },
  { path: '/verify', name: 'verify', component: () => import('../views/VerifyView.vue'), meta: { title: '身份核验' } },
  { path: '/family', name: 'family', component: () => import('../views/FamilyView.vue'), meta: { title: '家庭守护' } },
  { path: '/admin', name: 'admin', component: () => import('../views/AdminView.vue'), meta: { title: '管理后台' } },
  { path: '/login', name: 'login', component: () => import('../views/LoginView.vue'), meta: { title: '登录 / 注册' } },
  { path: '/science', name: 'science', component: () => import('../views/ScienceView.vue'), meta: { title: '科普动态' } },
  { path: '/science/news/:id', name: 'newsDetail', component: () => import('../views/NewsDetailView.vue'), meta: { title: '资讯详情' } },
  { path: '/science/knowledge/:id', name: 'knowledgeDetail', component: () => import('../views/KnowledgeDetailView.vue'), meta: { title: '知识精讲' } },
  { path: '/science/case/:id', name: 'caseDetail', component: () => import('../views/CaseDetailView.vue'), meta: { title: '判例详情' } },
  { path: '/science/video/:id', name: 'videoDetail', component: () => import('../views/VideoDetailView.vue'), meta: { title: '视频详情' } },
  { path: '/science/quiz', name: 'quiz', component: () => import('../views/QuizView.vue'), meta: { title: '反诈答题' } },
  { path: '/forum', name: 'forum', component: () => import('../views/ForumView.vue'), meta: { title: '反诈论坛' } },
  { path: '/forum/mine', name: 'forumMine', component: () => import('../views/ForumMineView.vue'), meta: { title: '我的社区' } },
  { path: '/forum/:id', name: 'postDetail', component: () => import('../views/PostDetailView.vue'), meta: { title: '帖子详情' } },
  { path: '/profile', name: 'profile', component: () => import('../views/ProfileView.vue'), meta: { title: '个人中心' } },
  { path: '/:pathMatch(.*)*', redirect: '/dashboard' },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() { return { top: 0 } },
})

router.afterEach((to) => {
  document.title = `${to.meta.title || '数析反诈'} · 数析反诈平台`
})

export default router
