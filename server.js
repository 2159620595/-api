// ============================================
// Fresh Harvest 电商系统后端 - app.js
// 完整版本 - 包含所有优化和新增功能
// ============================================

const express = require('express')
const cors = require('cors')
const jwt = require('jsonwebtoken')
const bcrypt = require('bcryptjs')
const mysql = require('mysql2/promise')
const pinyinMatch = require('pinyin-match')

const app = express()
const PORT = process.env.PORT || 3000
const JWT_SECRET =
  process.env.JWT_SECRET || 'your-secret-key-change-in-production'

// ============================================
// 数据库连接池配置
// ============================================
const pool = mysql.createPool({
  host: process.env.DB_HOST || '120.78.238.149',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '123456',
  database: process.env.DB_NAME || 'fresh_harvest',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  charset: 'utf8mb4',
  timezone: '+08:00', // 设置为中国标准时间（东八区）
})

// ============================================
// 中间件配置
// ============================================
app.use(
  cors({
    origin: '*', // 允许所有来源访问
    credentials: false, // 允许所有来源时需要设置为 false
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'PATCH'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
  })
)
// 增加请求体大小限制以支持头像上传（base64格式）
app.use(express.json({ limit: '10mb' }))
app.use(express.urlencoded({ extended: true, limit: '10mb' }))
app.use('/images', express.static('images'))

// 增强的请求日志中间件
app.use((req, res, next) => {
  const start = Date.now()

  res.on('finish', () => {
    const duration = Date.now() - start
    const logLevel = res.statusCode >= 400 ? '❌' : '✅'
    console.log(
      `${logLevel} [${new Date().toISOString()}] ${req.method} ${req.path} - ${res.statusCode} (${duration}ms)`
    )
  })

  next()
})

// ============================================
// 认证中间件
// ============================================
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization']
  const token = authHeader && authHeader.split(' ')[1]

  if (!token) {
    return res.status(401).json({ code: 401, message: '未授权访问，请先登录' })
  }

  jwt.verify(token, JWT_SECRET, async (err, decoded) => {
    if (err) {
      return res.status(403).json({ code: 403, message: '令牌无效或已过期' })
    }

    // 从数据库获取用户完整信息（包括 role 和 status）
    try {
      const [users] = await pool.execute(
        'SELECT id, username, role, status FROM users WHERE id = ?',
        [decoded.userId]
      )

      if (users.length === 0) {
        return res.status(403).json({ code: 403, message: '用户不存在' })
      }

      // 检查用户状态
      if (users[0].status === 'inactive') {
        return res
          .status(403)
          .json({ code: 403, message: '账户已被禁用，请联系管理员' })
      }

      req.user = {
        userId: users[0].id,
        username: users[0].username,
        role: users[0].role || 'user', // 兼容旧数据
      }
      next()
    } catch (error) {
      console.error('认证失败:', error)
      return res.status(500).json({ code: 500, message: '服务器错误' })
    }
  })
}

// ============================================
// 管理员权限验证中间件
// ============================================
const authenticateAdmin = (req, res, next) => {
  if (!req.user) {
    return res.status(401).json({
      code: 401,
      message: '未授权访问，请先登录',
    })
  }

  // 检查用户角色
  if (req.user.role !== 'admin') {
    return res.status(403).json({
      code: 403,
      message: '无权限访问，仅限管理员',
    })
  }

  next()
}

// ============================================
// 工具函数
// ============================================

// 生成订单号
const generateOrderNumber = () => {
  return (
    'ORD' + Date.now() + Math.random().toString(36).substr(2, 9).toUpperCase()
  )
}

// 统一响应格式
const sendResponse = (res, code, message, data = null) => {
  res.json({ code, message, data })
}

// 统一错误处理
const handleError = (res, error, customMessage = '服务器错误') => {
  console.error('Error:', error)
  res.status(500).json({
    code: 500,
    message: customMessage,
    error: process.env.NODE_ENV === 'development' ? error.message : undefined,
  })
}

// 订单状态流转规则
const ORDER_STATUS_FLOW = {
  pending: ['processing', 'cancelled'], // 待支付 -> 待发货/已取消
  processing: ['shipped', 'cancelled'], // 待发货 -> 已发货/已取消
  shipped: ['in_transit', 'delivered'], // 已发货 -> 运输中/已送达
  in_transit: ['delivered'], // 运输中 -> 已送达
  delivered: [], // 已送达（终态）
  cancelled: [], // 已取消（终态）
}

const STATUS_NAMES = {
  pending: '待支付',
  processing: '待发货',
  shipped: '已发货',
  in_transit: '运输中',
  delivered: '已送达',
  cancelled: '已取消',
}

// 模拟支付
async function simulatePayment() {
  await new Promise(resolve => setTimeout(resolve, 1000))
  const success = Math.random() > 0.1
  return {
    success,
    transactionId: success
      ? `TXN_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
      : null,
    message: success ? '支付成功' : '支付失败，请重试',
  }
}

// 生成物流信息
const generateLogisticsInfo = orderStatus => {
  const baseTraces = [
    {
      time: new Date(Date.now() - 4 * 24 * 60 * 60 * 1000).toISOString(),
      status: '已下单',
      description: '商家已接单，等待商家发货',
    },
  ]

  if (
    ['processing', 'shipped', 'in_transit', 'delivered'].includes(orderStatus)
  ) {
    baseTraces.push({
      time: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000).toISOString(),
      status: '已发货',
      description: '商家已发货，物流公司揽件中',
    })
  }

  if (['shipped', 'in_transit', 'delivered'].includes(orderStatus)) {
    baseTraces.push({
      time: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString(),
      status: '运输中',
      description: '快件已到达【深圳转运中心】',
    })
    baseTraces.push({
      time: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000).toISOString(),
      status: '运输中',
      description: '快件已到达【广州转运中心】',
    })
  }

  if (['in_transit', 'delivered'].includes(orderStatus)) {
    baseTraces.push({
      time: new Date(Date.now() - 12 * 60 * 60 * 1000).toISOString(),
      status: '派送中',
      description: '快件正在派送中，快递员：张三，电话：138****8888',
    })
  }

  if (orderStatus === 'delivered') {
    baseTraces.push({
      time: new Date(Date.now() - 2 * 60 * 60 * 1000).toISOString(),
      status: '已签收',
      description: '快件已签收，签收人：本人',
    })
  }

  return baseTraces
}

// ============================================
// 1. 用户认证路由
// ============================================

// 用户注册
app.post('/api/auth/register', async (req, res) => {
  try {
    const { username, password, confirm_password, phone, verification_code } =
      req.body

    if (!username || !password || !phone || !verification_code) {
      return sendResponse(res, 400, '请填写完整信息')
    }

    if (password !== confirm_password) {
      return sendResponse(res, 400, '两次输入的密码不一致')
    }

    if (verification_code !== '123456') {
      return sendResponse(res, 400, '验证码错误')
    }

    const [existingUsers] = await pool.query(
      'SELECT id FROM users WHERE username = ? OR phone = ?',
      [username, phone]
    )

    if (existingUsers.length > 0) {
      return sendResponse(res, 400, '用户名或手机号已存在')
    }

    const hashedPassword = await bcrypt.hash(password, 10)

    const [result] = await pool.query(
      'INSERT INTO users (username, password, phone) VALUES (?, ?, ?)',
      [username, hashedPassword, phone]
    )

    const token = jwt.sign({ userId: result.insertId, username }, JWT_SECRET, {
      expiresIn: '7d',
    })

    sendResponse(res, 200, '注册成功', {
      user_id: result.insertId,
      username,
      token,
    })
  } catch (error) {
    handleError(res, error, '注册失败')
  }
})

// 用户登录
app.post('/api/auth/login', async (req, res) => {
  try {
    const { username, password } = req.body

    if (!username || !password) {
      return sendResponse(res, 400, '请输入用户名和密码')
    }

    const [users] = await pool.query('SELECT * FROM users WHERE username = ?', [
      username,
    ])

    if (users.length === 0) {
      return sendResponse(res, 401, '用户名或密码错误')
    }

    const user = users[0]
    const isPasswordValid = await bcrypt.compare(password, user.password)

    if (!isPasswordValid) {
      return sendResponse(res, 401, '用户名或密码错误')
    }

    // ⭐ 检查用户状态
    if (user.status === 'inactive') {
      return sendResponse(res, 403, '账户已被禁用，请联系管理员')
    }

    const token = jwt.sign(
      { userId: user.id, username: user.username },
      JWT_SECRET,
      {
        expiresIn: '7d',
      }
    )

    sendResponse(res, 200, '登录成功', {
      token,
      user: {
        id: user.id,
        username: user.username,
        avatar: user.avatar,
        member_since: user.member_since,
        role: user.role || 'user', // ⭐ 添加 role 字段
        status: user.status || 'active', // ⭐ 添加 status 字段
        balance: user.balance,
        membership_level: user.membership_level,
        total_recharge: user.total_recharge,
      },
    })
  } catch (error) {
    handleError(res, error, '登录失败')
  }
})

// 发送验证码
app.post('/api/auth/send-code', async (req, res) => {
  try {
    const { phone } = req.body

    if (!phone) {
      return sendResponse(res, 400, '请输入手机号')
    }

    const code = Math.floor(100000 + Math.random() * 900000).toString()
    const expiredAt = new Date(Date.now() + 5 * 60 * 1000)

    await pool.query(
      'INSERT INTO verification_codes (phone, code, expired_at) VALUES (?, ?, ?)',
      [phone, code, expiredAt]
    )

    console.log(`验证码发送到 ${phone}: ${code}`)

    sendResponse(res, 200, '验证码已发送', {
      code: process.env.NODE_ENV === 'development' ? code : undefined,
    })
  } catch (error) {
    handleError(res, error, '发送验证码失败')
  }
})

// 第三方登录
app.post('/api/auth/third-party', async (req, res) => {
  try {
    sendResponse(res, 200, '第三方登录功能开发中')
  } catch (error) {
    handleError(res, error, '第三方登录失败')
  }
})

// ============================================
// 2. 首页路由
// ============================================

// 获取首页数据
app.get('/api/home', async (req, res) => {
  try {
    const userId = req.query.user_id || null

    // 从请求头获取当前登录用户ID（用于点赞状态）
    const token = req.headers.authorization?.split(' ')[1]
    let currentUserId = null

    if (token) {
      try {
        const decoded = jwt.verify(token, JWT_SECRET)
        currentUserId = decoded.userId
      } catch {
        // Token无效或过期，继续作为未登录用户
      }
    }

    const [
      banners,
      categories,
      popularPicks,
      customerFavorites,
      newArrivals,
      limitedOffers,
      customerReviews,
    ] = await Promise.all([
      pool
        .query(
          'SELECT * FROM banners WHERE is_active = TRUE ORDER BY sort_order'
        )
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query('SELECT * FROM categories ORDER BY sort_order')
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query(
          `
        SELECT p.*, 
          COALESCE(c.name, '未分类') as category,
          CASE WHEN f.id IS NOT NULL THEN TRUE ELSE FALSE END as is_favorite
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.id
        LEFT JOIN favorites f ON p.id = f.product_id AND f.user_id = ?
        WHERE c.id IN (1, 2, 3, 4)
        ORDER BY RAND()
        LIMIT 50
      `,
          [userId || currentUserId]
        )
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query(
          `
        SELECT p.*, 
          COALESCE(c.name, '未分类') as category
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.id
        INNER JOIN (
          SELECT product_id, COUNT(*) as fav_count
          FROM favorites 
          GROUP BY product_id 
          ORDER BY fav_count DESC 
          LIMIT 50
        ) f ON p.id = f.product_id
        WHERE c.id IN (1, 2, 3, 4)
        ORDER BY f.fav_count DESC
        LIMIT 50
      `
        )
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query(
          `        SELECT p.*, 
          COALESCE(c.name, '未分类') as category 
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.id
          WHERE p.is_new = TRUE AND c.id IN (1, 2, 3, 4)
          ORDER BY RAND()
          LIMIT 50`
        )
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query(
          `        SELECT p.*, 
          COALESCE(c.name, '未分类') as category 
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.id
          WHERE p.is_discount = TRUE AND c.id IN (1, 2, 3, 4)
          ORDER BY RAND()
          LIMIT 50`
        )
        .then(([rows]) => rows)
        .catch(() => []),
      pool
        .query(
          `
        SELECT r.*, u.username as user_name, u.avatar as user_avatar
        FROM reviews r
        JOIN users u ON r.user_id = u.id
        ORDER BY r.created_at DESC
        LIMIT 5
      `
        )
        .then(([rows]) => rows)
        .catch(() => []),
    ])

    // 如果用户已登录，获取用户对客户评价的点赞/踩状态
    if (currentUserId && customerReviews.length > 0) {
      const reviewIds = customerReviews.map(r => r.id)
      const [userLikes] = await pool.query(
        `SELECT review_id, type FROM review_likes 
         WHERE user_id = ? AND review_id IN (?)`,
        [currentUserId, reviewIds]
      )

      // 创建一个映射
      const likesMap = {}
      userLikes.forEach(like => {
        likesMap[like.review_id] = like.type
      })

      // 为每条评论添加用户的操作状态
      customerReviews.forEach(review => {
        review.userAction = likesMap[review.id] || null
      })
    } else {
      // 未登录用户，所有评论的userAction都为null
      customerReviews.forEach(review => {
        review.userAction = null
      })
    }

    sendResponse(res, 200, '获取成功', {
      banner: banners,
      categories,
      popular_picks: popularPicks,
      customer_favorites: customerFavorites,
      new_arrivals: newArrivals,
      limited_offers: limitedOffers,
      customer_reviews: customerReviews,
    })
  } catch (error) {
    handleError(res, error, '获取首页数据失败')
  }
})

// 搜索商品
app.get('/api/search', async (req, res) => {
  try {
    const { keyword, page = 1, page_size = 20 } = req.query
    const offset = (page - 1) * page_size

    if (!keyword) {
      return sendResponse(res, 400, '请输入搜索关键词')
    }

    const searchTerm = `%${keyword}%`

    const [products] = await pool.query(
      `
      SELECT * FROM products
      WHERE name LIKE ? OR name_en LIKE ? OR description LIKE ?
      LIMIT ? OFFSET ?
    `,
      [searchTerm, searchTerm, searchTerm, parseInt(page_size), offset]
    )

    const [[{ total }]] = await pool.query(
      `
      SELECT COUNT(*) as total FROM products
      WHERE name LIKE ? OR name_en LIKE ? OR description LIKE ?
    `,
      [searchTerm, searchTerm, searchTerm]
    )

    sendResponse(res, 200, '搜索成功', {
      total,
      page: parseInt(page),
      page_size: parseInt(page_size),
      products,
    })
  } catch (error) {
    handleError(res, error, '搜索失败')
  }
})

// ============================================
// 3. 商品路由
// ============================================

// 获取商品详情
app.get('/api/products/:id', async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.query.user_id || null

    // 从请求头获取当前登录用户ID（用于点赞状态）
    const token = req.headers.authorization?.split(' ')[1]
    let currentUserId = null

    if (token) {
      try {
        const decoded = jwt.verify(token, JWT_SECRET)
        currentUserId = decoded.userId
      } catch {
        // Token无效或过期，继续作为未登录用户
      }
    }

    const [[product]] = await pool.query(
      `
      SELECT p.*,
        CASE WHEN f.id IS NOT NULL THEN TRUE ELSE FALSE END as is_favorite
      FROM products p
      LEFT JOIN favorites f ON p.id = f.product_id AND f.user_id = ?
      WHERE p.id = ?
    `,
      [userId || currentUserId, id]
    )

    if (!product) {
      return sendResponse(res, 404, '商品不存在')
    }

    const [reviews] = await pool.query(
      `
      SELECT r.*, u.username as user_name, u.avatar as user_avatar
      FROM reviews r
      JOIN users u ON r.user_id = u.id
      WHERE r.product_id = ?
      ORDER BY r.created_at DESC
    `,
      [id]
    )

    // 如果用户已登录，获取用户对这些评论的点赞/踩状态
    if (currentUserId && reviews.length > 0) {
      const reviewIds = reviews.map(r => r.id)
      const [userLikes] = await pool.query(
        `SELECT review_id, type FROM review_likes 
         WHERE user_id = ? AND review_id IN (?)`,
        [currentUserId, reviewIds]
      )

      // 创建一个映射
      const likesMap = {}
      userLikes.forEach(like => {
        likesMap[like.review_id] = like.type
      })

      // 为每条评论添加用户的操作状态
      reviews.forEach(review => {
        review.userAction = likesMap[review.id] || null
      })
    } else {
      // 未登录用户，所有评论的userAction都为null
      reviews.forEach(review => {
        review.userAction = null
      })
    }

    const [relatedProducts] = await pool.query(
      `
      SELECT * FROM products
      WHERE category_id = ? AND id != ?
      LIMIT 3
    `,
      [product.category_id, id]
    )

    sendResponse(res, 200, '获取成功', {
      product,
      reviews,
      related_products: relatedProducts,
    })
  } catch (error) {
    handleError(res, error, '获取商品详情失败')
  }
})

// 根据分类获取商品
app.get('/api/categories/:id/products', async (req, res) => {
  try {
    const { id } = req.params
    const { page = 1, page_size = 20, sort = 'default' } = req.query
    const offset = (page - 1) * page_size

    let orderBy = 'p.created_at DESC'

    switch (sort) {
      case 'price_asc':
        orderBy = 'p.price ASC'
        break
      case 'price_desc':
        orderBy = 'p.price DESC'
        break
      case 'rating':
        orderBy = 'p.rating DESC'
        break
      case 'sales':
        orderBy = 'p.sales_count DESC'
        break
    }

    const [products] = await pool.query(
      `
      SELECT * FROM products p
      WHERE p.category_id = ?
      ORDER BY ${orderBy}
      LIMIT ? OFFSET ?
    `,
      [id, parseInt(page_size), offset]
    )

    const [[{ total }]] = await pool.query(
      'SELECT COUNT(*) as total FROM products WHERE category_id = ?',
      [id]
    )

    sendResponse(res, 200, '获取成功', {
      total,
      page: parseInt(page),
      page_size: parseInt(page_size),
      products,
    })
  } catch (error) {
    handleError(res, error, '获取分类商品失败')
  }
})

// ============================================
// 4. 购物车路由
// ============================================

// 获取购物车
app.get('/api/cart', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId

    // 获取购物车商品
    const [cartItems] = await pool.query(
      `
      SELECT c.*, p.name, p.name_en, p.price, p.image_url, p.stock,
        (c.quantity * p.price) as subtotal
      FROM cart c
      JOIN products p ON c.product_id = p.id
      WHERE c.user_id = ?
      ORDER BY c.created_at DESC
    `,
      [userId]
    )

    // 获取用户会员等级和折扣信息
    const [[userInfo]] = await pool.query(
      'SELECT membership_level FROM users WHERE id = ?',
      [userId]
    )

    const [[membershipInfo]] = await pool.query(
      'SELECT discount_rate FROM membership_levels WHERE level_name = ?',
      [userInfo.membership_level || '普通会员']
    )

    const discountRate = membershipInfo?.discount_rate || 1.0
    const membershipLevel = userInfo.membership_level || '普通会员'

    // 计算价格
    const originalSubtotal = cartItems.reduce(
      (sum, item) => sum + parseFloat(item.subtotal),
      0
    )

    // 应用会员折扣
    const discountedSubtotal = originalSubtotal * discountRate
    const discountAmount = originalSubtotal - discountedSubtotal

    // 计算运费（满100免运费）
    const shipping = discountedSubtotal >= 100 ? 0 : 10
    const total = discountedSubtotal + shipping

    sendResponse(res, 200, '获取成功', {
      items: cartItems,
      original_subtotal: originalSubtotal.toFixed(2),
      discount_amount: discountAmount.toFixed(2),
      subtotal: discountedSubtotal.toFixed(2),
      shipping: shipping.toFixed(2),
      total: total.toFixed(2),
      membership_info: {
        level: membershipLevel,
        discount_rate: discountRate,
        discount_percentage: Math.round((1 - discountRate) * 100),
      },
    })
  } catch (error) {
    handleError(res, error, '获取购物车失败')
  }
})

// 添加到购物车
app.post('/api/cart', authenticateToken, async (req, res) => {
  try {
    const { product_id, quantity = 1 } = req.body

    if (!product_id) {
      return sendResponse(res, 400, '商品ID不能为空')
    }

    const [[product]] = await pool.query(
      'SELECT * FROM products WHERE id = ?',
      [product_id]
    )
    if (!product) {
      return sendResponse(res, 404, '商品不存在')
    }

    if (product.stock < quantity) {
      return sendResponse(res, 400, '库存不足')
    }

    const [[existingItem]] = await pool.query(
      'SELECT * FROM cart WHERE user_id = ? AND product_id = ?',
      [req.user.userId, product_id]
    )

    if (existingItem) {
      const newQuantity = existingItem.quantity + quantity
      if (product.stock < newQuantity) {
        return sendResponse(res, 400, '库存不足')
      }

      await pool.query('UPDATE cart SET quantity = ? WHERE id = ?', [
        newQuantity,
        existingItem.id,
      ])
    } else {
      await pool.query(
        'INSERT INTO cart (user_id, product_id, quantity) VALUES (?, ?, ?)',
        [req.user.userId, product_id, quantity]
      )
    }

    sendResponse(res, 200, '添加成功')
  } catch (error) {
    handleError(res, error, '添加到购物车失败')
  }
})

// 更新购物车商品数量
app.put('/api/cart/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const { quantity } = req.body

    if (!quantity || quantity < 1) {
      return sendResponse(res, 400, '数量必须大于0')
    }

    const [[cartItem]] = await pool.query(
      'SELECT c.*, p.stock FROM cart c JOIN products p ON c.product_id = p.id WHERE c.id = ? AND c.user_id = ?',
      [id, req.user.userId]
    )

    if (!cartItem) {
      return sendResponse(res, 404, '购物车项不存在')
    }

    if (cartItem.stock < quantity) {
      return sendResponse(res, 400, '库存不足')
    }

    await pool.query(
      'UPDATE cart SET quantity = ? WHERE id = ? AND user_id = ?',
      [quantity, id, req.user.userId]
    )

    sendResponse(res, 200, '更新成功')
  } catch (error) {
    handleError(res, error, '更新购物车失败')
  }
})

// 删除购物车商品
app.delete('/api/cart/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params

    const [result] = await pool.query(
      'DELETE FROM cart WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (result.affectedRows === 0) {
      return sendResponse(res, 404, '购物车项不存在')
    }

    sendResponse(res, 200, '删除成功')
  } catch (error) {
    handleError(res, error, '删除购物车商品失败')
  }
})

// 清空购物车
app.delete('/api/cart', authenticateToken, async (req, res) => {
  try {
    const [result] = await pool.query('DELETE FROM cart WHERE user_id = ?', [
      req.user.userId,
    ])

    sendResponse(res, 200, '购物车已清空', {
      deletedCount: result.affectedRows,
    })
  } catch (error) {
    handleError(res, error, '清空购物车失败')
  }
})

// 批量删除购物车商品
app.post('/api/cart/batch-delete', authenticateToken, async (req, res) => {
  try {
    const { ids } = req.body

    if (!ids || !Array.isArray(ids) || ids.length === 0) {
      return sendResponse(res, 400, '请提供要删除的商品ID列表')
    }

    const placeholders = ids.map(() => '?').join(',')
    const [result] = await pool.query(
      `DELETE FROM cart WHERE id IN (${placeholders}) AND user_id = ?`,
      [...ids, req.user.userId]
    )

    sendResponse(res, 200, '批量删除成功', {
      deletedCount: result.affectedRows,
    })
  } catch (error) {
    handleError(res, error, '批量删除购物车商品失败')
  }
})

// 购物车商品选中/取消选中
app.put('/api/cart/:id/select', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const { selected } = req.body

    if (typeof selected !== 'boolean') {
      return sendResponse(res, 400, '选中状态必须是布尔值')
    }

    const [[cartItem]] = await pool.query(
      'SELECT * FROM cart WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (!cartItem) {
      return sendResponse(res, 404, '购物车项不存在')
    }

    await pool.query(
      'UPDATE cart SET selected = ? WHERE id = ? AND user_id = ?',
      [selected, id, req.user.userId]
    )

    sendResponse(res, 200, '选中状态更新成功')
  } catch (error) {
    handleError(res, error, '更新选中状态失败')
  }
})

// 全选/取消全选
app.put('/api/cart/select-all', authenticateToken, async (req, res) => {
  try {
    const { selected } = req.body

    if (typeof selected !== 'boolean') {
      return sendResponse(res, 400, '选中状态必须是布尔值')
    }

    const [result] = await pool.query(
      'UPDATE cart SET selected = ? WHERE user_id = ?',
      [selected, req.user.userId]
    )

    sendResponse(res, 200, '全选状态更新成功', {
      updatedCount: result.affectedRows,
    })
  } catch (error) {
    handleError(res, error, '更新全选状态失败')
  }
})

// 获取购物车数量
app.get('/api/cart/count', authenticateToken, async (req, res) => {
  try {
    const [[result]] = await pool.query(
      'SELECT SUM(quantity) as count FROM cart WHERE user_id = ?',
      [req.user.userId]
    )

    const count = result.count || 0

    sendResponse(res, 200, '获取成功', { count })
  } catch (error) {
    handleError(res, error, '获取购物车数量失败')
  }
})

// ============================================
// 5. 订单路由（优化版）
// ============================================

// 创建订单
app.post('/api/orders', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    await connection.beginTransaction()

    const {
      items,
      shipping_address,
      delivery_method,
      payment_method,
      remark,
      shipping_fee,
      total_amount,
    } = req.body

    if (!items || items.length === 0) {
      return sendResponse(res, 400, '订单商品不能为空')
    }

    if (!shipping_address) {
      return sendResponse(res, 400, '收货地址不能为空')
    }

    const orderNumber = generateOrderNumber()

    let calculatedSubtotal = 0
    const orderItems = []

    for (const item of items) {
      const [[product]] = await connection.query(
        'SELECT * FROM products WHERE id = ?',
        [item.product_id]
      )

      if (!product) {
        throw new Error(`商品ID ${item.product_id} 不存在`)
      }

      if (product.stock < item.quantity) {
        throw new Error(`商品 ${product.name} 库存不足`)
      }

      const subtotal = product.price * item.quantity
      calculatedSubtotal += subtotal

      orderItems.push({
        product_id: product.id,
        product_name: product.name,
        product_image: product.image_url,
        quantity: item.quantity,
        price: product.price,
        subtotal,
      })

      await connection.query(
        'UPDATE products SET stock = stock - ?, sales_count = sales_count + ? WHERE id = ?',
        [item.quantity, item.quantity, product.id]
      )
    }

    // 获取用户会员等级和折扣率
    const [[userInfo]] = await connection.query(
      'SELECT membership_level FROM users WHERE id = ?',
      [req.user.userId]
    )

    const [[membershipInfo]] = await connection.query(
      'SELECT discount_rate FROM membership_levels WHERE level_name = ?',
      [userInfo.membership_level || '普通会员']
    )

    const discountRate = membershipInfo?.discount_rate || 1.0

    // 计算折扣后的商品总价
    const discountedSubtotal = calculatedSubtotal * discountRate

    // 使用前端传递的运费和总金额，如果没有则使用计算值
    const shippingFee =
      shipping_fee !== undefined
        ? parseFloat(shipping_fee)
        : delivery_method === 'express'
          ? 10.0
          : 5.0
    const finalTotal =
      total_amount !== undefined
        ? parseFloat(total_amount)
        : discountedSubtotal + shippingFee

    const [orderResult] = await connection.query(
      `
      INSERT INTO orders (order_number, user_id, total_amount, shipping_fee, 
        status, payment_method, delivery_method, shipping_address, remark,
        original_amount, discount_rate, membership_level)
      VALUES (?, ?, ?, ?, 'pending', ?, ?, ?, ?, ?, ?, ?)
    `,
      [
        orderNumber,
        req.user.userId,
        finalTotal,
        shippingFee,
        payment_method,
        delivery_method,
        shipping_address,
        remark,
        calculatedSubtotal, // 原始商品总价
        discountRate, // 折扣率
        userInfo.membership_level || '普通会员', // 会员等级
      ]
    )

    const orderId = orderResult.insertId

    for (const item of orderItems) {
      await connection.query(
        `
        INSERT INTO order_items (order_id, product_id, product_name, product_image, quantity, price, subtotal)
        VALUES (?, ?, ?, ?, ?, ?, ?)
      `,
        [
          orderId,
          item.product_id,
          item.product_name,
          item.product_image,
          item.quantity,
          item.price,
          item.subtotal,
        ]
      )
    }

    await connection.query(
      `
      INSERT INTO order_status_history (order_id, status, status_name)
      VALUES (?, 'pending', '订单已创建')
    `,
      [orderId]
    )

    await connection.query('DELETE FROM cart WHERE user_id = ?', [
      req.user.userId,
    ])

    await connection.commit()

    sendResponse(res, 200, '订单创建成功', {
      order_id: orderId,
      order_number: orderNumber,
    })
  } catch (error) {
    await connection.rollback()
    handleError(res, error, error.message || '创建订单失败')
  } finally {
    connection.release()
  }
})

// 获取订单列表（优化版 - 带分页和total）
app.get('/api/orders', authenticateToken, async (req, res) => {
  try {
    const { status, page = 1, page_size = 10 } = req.query
    const offset = (page - 1) * page_size

    let whereClause = 'WHERE user_id = ?'
    const params = [req.user.userId]

    if (status && status !== 'all') {
      whereClause += ' AND status = ?'
      params.push(status)
    }

    // 获取总数
    const [[{ total }]] = await pool.query(
      `SELECT COUNT(*) as total FROM orders ${whereClause}`,
      params
    )

    // 获取订单列表
    const query = `SELECT * FROM orders ${whereClause} ORDER BY created_at DESC LIMIT ? OFFSET ?`
    const queryParams = [...params, parseInt(page_size), offset]
    const [orders] = await pool.query(query, queryParams)

    // 为每个订单获取商品信息和评价状态
    const ordersWithItems = await Promise.all(
      orders.map(async order => {
        const [orderItems] = await pool.query(
          `
          SELECT 
            oi.id,
            oi.order_id,
            oi.product_id,
            oi.quantity,
            oi.price,
            COALESCE(p.name, oi.product_name) as product_name,
            COALESCE(p.image_url, oi.product_image) as product_image
          FROM order_items oi
          LEFT JOIN products p ON oi.product_id = p.id
          WHERE oi.order_id = ?
        `,
          [order.id]
        )

        // 检查订单是否已评价
        const [[reviewCheck]] = await pool.query(
          'SELECT COUNT(*) as review_count FROM reviews WHERE order_id = ?',
          [order.id]
        )

        return {
          ...order,
          items: orderItems,
          is_reviewed: reviewCheck.review_count > 0,
        }
      })
    )

    // 统计各状态订单数量（修复：单独统计每个状态）
    const [[counts]] = await pool.query(
      `
      SELECT 
        COALESCE(SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END), 0) as to_pay,
        COALESCE(SUM(CASE WHEN status = 'processing' THEN 1 ELSE 0 END), 0) as to_ship,
        COALESCE(SUM(CASE WHEN status = 'shipped' THEN 1 ELSE 0 END), 0) as shipped,
        COALESCE(SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END), 0) as in_transit,
        COALESCE(SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END), 0) as to_review,
        COALESCE(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 0) as cancelled
      FROM orders WHERE user_id = ?
    `,
      [req.user.userId]
    )

    const countsWithNumbers = {
      to_pay: parseInt(counts.to_pay) || 0,
      to_ship: parseInt(counts.to_ship) || 0,
      shipped: parseInt(counts.shipped) || 0,
      in_transit: parseInt(counts.in_transit) || 0,
      to_review: parseInt(counts.to_review) || 0,
      cancelled: parseInt(counts.cancelled) || 0,
    }

    sendResponse(res, 200, '获取成功', {
      orders: ordersWithItems,
      total: parseInt(total),
      page: parseInt(page),
      page_size: parseInt(page_size),
      counts: countsWithNumbers,
    })
  } catch (error) {
    console.error('❌ 获取订单列表失败:', error)
    handleError(res, error, '获取订单列表失败')
  }
})

// ============================================
// 订单搜索（支持模糊搜索和拼音搜索）
// 注意：必须放在 /api/orders/:id 之前，否则 search 会被当作 id
// ============================================

app.get('/api/orders/search', authenticateToken, async (req, res) => {
  try {
    const { keyword, page = 1, page_size = 10 } = req.query
    const offset = (page - 1) * page_size
    const userId = req.user.userId

    console.log('🔍 收到搜索请求:', { keyword, page, page_size, userId })

    if (!keyword || !keyword.trim()) {
      return sendResponse(res, 400, '请输入搜索关键词')
    }

    const searchTerm = `%${keyword.trim()}%`

    // 模糊搜索：订单号、商品名称、收货人姓名、手机号
    const query = `
      SELECT DISTINCT o.* 
      FROM orders o
      LEFT JOIN order_items oi ON o.id = oi.order_id
      WHERE o.user_id = ?
        AND (
          o.order_number LIKE ?
          OR oi.product_name LIKE ?
          OR o.shipping_address LIKE ?
        )
      ORDER BY o.created_at DESC
      LIMIT ? OFFSET ?
    `

    const [orders] = await pool.query(query, [
      userId,
      searchTerm,
      searchTerm,
      searchTerm,
      parseInt(page_size),
      offset,
    ])

    console.log('🔍 数据库搜索结果数量:', orders.length)

    // 获取订单商品信息和评价状态
    const ordersWithItems = await Promise.all(
      orders.map(async order => {
        const [orderItems] = await pool.query(
          `
          SELECT 
            oi.id,
            oi.order_id,
            oi.product_id,
            oi.quantity,
            oi.price,
            COALESCE(p.name, oi.product_name) as product_name,
            COALESCE(p.image_url, oi.product_image) as product_image
          FROM order_items oi
          LEFT JOIN products p ON oi.product_id = p.id
          WHERE oi.order_id = ?
        `,
          [order.id]
        )

        // 检查订单是否已评价
        const [[reviewCheck]] = await pool.query(
          'SELECT COUNT(*) as review_count FROM reviews WHERE order_id = ?',
          [order.id]
        )

        return {
          ...order,
          items: orderItems,
          is_reviewed: reviewCheck.review_count > 0,
        }
      })
    )

    // 🆕 拼音搜索增强：如果数据库搜索结果较少，尝试拼音匹配
    const finalOrders = [...ordersWithItems]
    if (ordersWithItems.length < 5 && /^[a-zA-Z]+$/.test(keyword.trim())) {
      // 如果关键词是纯字母，可能是拼音搜索
      const allOrdersQuery = `
        SELECT DISTINCT o.* 
        FROM orders o
        LEFT JOIN order_items oi ON o.id = oi.order_id
        WHERE o.user_id = ?
        ORDER BY o.created_at DESC
        LIMIT 100
      `
      const [allOrders] = await pool.query(allOrdersQuery, [userId])

      const pinyinMatched = []
      for (const order of allOrders) {
        const [items] = await pool.query(
          'SELECT product_name FROM order_items WHERE order_id = ?',
          [order.id]
        )

        // 检查商品名称是否匹配拼音
        const hasMatch = items.some(item =>
          pinyinMatch.match(item.product_name, keyword.trim())
        )

        if (hasMatch) {
          const [orderItems] = await pool.query(
            `
            SELECT 
              oi.id,
              oi.order_id,
              oi.product_id,
              oi.quantity,
              oi.price,
              COALESCE(p.name, oi.product_name) as product_name,
              COALESCE(p.image_url, oi.product_image) as product_image
            FROM order_items oi
            LEFT JOIN products p ON oi.product_id = p.id
            WHERE oi.order_id = ?
          `,
            [order.id]
          )

          // 检查订单是否已评价
          const [[reviewCheck]] = await pool.query(
            'SELECT COUNT(*) as review_count FROM reviews WHERE order_id = ?',
            [order.id]
          )

          pinyinMatched.push({
            ...order,
            items: orderItems,
            is_reviewed: reviewCheck.review_count > 0,
          })
        }
      }

      // 合并结果并去重
      const existingIds = new Set(ordersWithItems.map(o => o.id))
      pinyinMatched.forEach(order => {
        if (!existingIds.has(order.id)) {
          finalOrders.push(order)
        }
      })
    }

    const responseData = {
      orders: finalOrders.slice(0, parseInt(page_size)),
      total: finalOrders.length,
      page: parseInt(page),
      page_size: parseInt(page_size),
      keyword,
    }

    console.log('🔍 返回搜索结果:', {
      订单数量: responseData.orders.length,
      总数: responseData.total,
    })

    sendResponse(res, 200, '搜索成功', responseData)
  } catch (error) {
    console.error('❌ 搜索订单失败:', error)
    handleError(res, error, '搜索订单失败')
  }
})

// 获取订单详情
app.get('/api/orders/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params

    const [[order]] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    const [items] = await pool.query(
      `
      SELECT 
        oi.id,
        oi.order_id,
        oi.product_id,
        oi.quantity,
        oi.price,
        COALESCE(p.name, oi.product_name) as product_name,
        COALESCE(p.image_url, oi.product_image) as product_image
      FROM order_items oi
      LEFT JOIN products p ON oi.product_id = p.id
      WHERE oi.order_id = ?
    `,
      [id]
    )

    const [statusHistory] = await pool.query(
      'SELECT * FROM order_status_history WHERE order_id = ? ORDER BY created_at',
      [id]
    )

    sendResponse(res, 200, '获取成功', {
      order,
      items,
      status_history: statusHistory,
    })
  } catch (error) {
    handleError(res, error, '获取订单详情失败')
  }
})

// 更新订单状态（优化版 - 带流转验证）
app.put('/api/orders/:id/status', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    await connection.beginTransaction()

    const { id } = req.params
    const { status } = req.body
    const userId = req.user.userId

    const validStatuses = Object.keys(ORDER_STATUS_FLOW)
    if (!validStatuses.includes(status)) {
      return sendResponse(res, 400, '无效的订单状态')
    }

    const [[order]] = await connection.query(
      'SELECT id, status, order_number FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    const currentStatus = order.status

    if (currentStatus === status) {
      await connection.commit()
      return sendResponse(res, 200, '订单状态未变化', { order })
    }

    const allowedNextStatuses = ORDER_STATUS_FLOW[currentStatus] || []
    if (!allowedNextStatuses.includes(status)) {
      await connection.rollback()
      return sendResponse(
        res,
        400,
        `订单状态不能从"${STATUS_NAMES[currentStatus]}"变更为"${STATUS_NAMES[status]}"`
      )
    }

    console.log(
      `🔄 更新订单状态: ${id} (${order.order_number}) ${currentStatus} -> ${status}`
    )

    await connection.query(
      'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ? AND user_id = ?',
      [status, id, userId]
    )

    await connection.query(
      `
      INSERT INTO order_status_history (order_id, status, status_name)
      VALUES (?, ?, ?)
    `,
      [id, status, STATUS_NAMES[status]]
    )

    if (
      status === 'cancelled' &&
      ['pending', 'processing'].includes(currentStatus)
    ) {
      const [orderItems] = await connection.query(
        'SELECT product_id, quantity FROM order_items WHERE order_id = ?',
        [id]
      )

      for (const item of orderItems) {
        await connection.query(
          'UPDATE products SET stock = stock + ?, sales_count = GREATEST(0, sales_count - ?) WHERE id = ?',
          [item.quantity, item.quantity, item.product_id]
        )
      }
      console.log(`📦 已恢复订单 ${id} 的商品库存`)
    }

    await connection.commit()

    const [[updatedOrder]] = await connection.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    console.log(`✅ 订单状态更新成功: ${id} -> ${status}`)

    sendResponse(res, 200, '订单状态更新成功', updatedOrder)
  } catch (error) {
    await connection.rollback()
    console.error('❌ 更新订单状态失败:', error)
    handleError(res, error, '更新订单状态失败')
  } finally {
    connection.release()
  }
})

// 支付订单
app.post('/api/orders/:id/pay', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    const { id } = req.params
    const { payment_method, use_balance } = req.body
    const userId = req.user.userId

    const [[order]] = await connection.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    if (order.status !== 'pending') {
      return sendResponse(res, 400, '订单状态不允许支付')
    }

    await connection.beginTransaction()

    try {
      if (use_balance && payment_method === 'balance') {
        // 使用余额支付
        const [result] = await connection.query(
          `
          CALL sp_process_balance_payment(?, ?, ?, ?)
        `,
          [userId, order.total_amount, id, `订单支付: ${order.order_number}`]
        )

        await connection.query(
          'UPDATE orders SET status = ?, payment_method = ?, updated_at = NOW() WHERE id = ?',
          ['processing', 'balance', id]
        )

        await connection.query(
          `
          INSERT INTO order_status_history (order_id, status, status_name)
          VALUES (?, 'processing', '余额支付成功')
        `,
          [id]
        )

        await connection.commit()

        sendResponse(res, 200, '余额支付成功', {
          order_id: id,
          payment_method: 'balance',
          paid_amount: order.total_amount,
          balance_after: result[0][0].balance_after,
        })
      } else {
        // 其他支付方式
        const paymentResult = await simulatePayment()

        if (paymentResult.success) {
          await connection.query(
            'UPDATE orders SET status = ?, payment_method = ?, updated_at = NOW() WHERE id = ?',
            ['processing', payment_method, id]
          )

          await connection.query(
            `
            INSERT INTO order_status_history (order_id, status, status_name)
            VALUES (?, 'processing', '支付成功')
          `,
            [id]
          )

          await connection.commit()

          sendResponse(res, 200, '支付成功', {
            order_id: id,
            payment_method,
            transaction_id: paymentResult.transactionId,
          })
        } else {
          await connection.rollback()
          sendResponse(res, 400, '支付失败', paymentResult)
        }
      }
    } catch (error) {
      await connection.rollback()
      if (error.message === '余额不足') {
        sendResponse(res, 400, '余额不足')
      } else {
        throw error
      }
    }
  } catch (error) {
    handleError(res, error, '支付处理失败')
  } finally {
    connection.release()
  }
})

// 取消订单
app.put('/api/orders/:id/cancel', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    await connection.beginTransaction()

    const { id } = req.params

    const [[order]] = await connection.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    if (order.status !== 'pending') {
      return sendResponse(res, 400, '只能取消待支付的订单')
    }

    await connection.query(
      'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?',
      ['cancelled', id]
    )

    const [orderItems] = await connection.query(
      'SELECT product_id, quantity FROM order_items WHERE order_id = ?',
      [id]
    )

    for (const item of orderItems) {
      await connection.query(
        'UPDATE products SET stock = stock + ?, sales_count = sales_count - ? WHERE id = ?',
        [item.quantity, item.quantity, item.product_id]
      )
    }

    await connection.query(
      `
      INSERT INTO order_status_history (order_id, status, status_name)
      VALUES (?, 'cancelled', '订单已取消')
    `,
      [id]
    )

    await connection.commit()

    sendResponse(res, 200, '订单已取消')
  } catch (error) {
    await connection.rollback()
    handleError(res, error, '取消订单失败')
  } finally {
    connection.release()
  }
})

// 确认收货
app.put('/api/orders/:id/confirm', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.user.userId

    const [[order]] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    if (!['shipped', 'in_transit'].includes(order.status)) {
      return sendResponse(res, 400, '当前订单状态不允许确认收货')
    }

    await pool.query(
      'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ? AND user_id = ?',
      ['delivered', id, userId]
    )

    await pool.query(
      `
      INSERT INTO order_status_history (order_id, status, status_name)
      VALUES (?, 'delivered', '用户确认收货')
    `,
      [id]
    )

    sendResponse(res, 200, '确认收货成功')
  } catch (error) {
    handleError(res, error, '确认收货失败')
  }
})

// 删除订单
app.delete('/api/orders/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.user.userId

    const [[order]] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    if (order.status !== 'cancelled') {
      return sendResponse(res, 400, '只能删除已取消的订单')
    }

    await pool.query('DELETE FROM orders WHERE id = ? AND user_id = ?', [
      id,
      userId,
    ])

    await pool.query('DELETE FROM order_items WHERE order_id = ?', [id])
    await pool.query('DELETE FROM order_status_history WHERE order_id = ?', [
      id,
    ])

    sendResponse(res, 200, '订单删除成功')
  } catch (error) {
    handleError(res, error, '删除订单失败')
  }
})

// 再次购买
app.post('/api/orders/:id/buy-again', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.user.userId

    const [[order]] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [id, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    const [items] = await pool.query(
      'SELECT * FROM order_items WHERE order_id = ?',
      [id]
    )

    const availableItems = []
    for (const item of items) {
      const [[product]] = await pool.query(
        'SELECT * FROM products WHERE id = ?',
        [item.product_id]
      )

      if (product && product.stock > 0) {
        availableItems.push({
          product_id: item.product_id,
          quantity: Math.min(item.quantity, product.stock),
        })
      }
    }

    if (availableItems.length === 0) {
      return sendResponse(res, 400, '订单中的商品已下架或库存不足')
    }

    sendResponse(res, 200, '商品已添加到购物车', {
      items: availableItems,
    })
  } catch (error) {
    handleError(res, error, '再次购买失败')
  }
})

// 立即购买
app.post('/api/buy-now', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    await connection.beginTransaction()

    const {
      product_id,
      quantity,
      shipping_address,
      delivery_method,
      payment_method,
      remark,
    } = req.body

    if (!product_id || !quantity) {
      return sendResponse(res, 400, '商品信息不完整')
    }

    if (!shipping_address) {
      return sendResponse(res, 400, '收货地址不能为空')
    }

    const [[product]] = await connection.query(
      'SELECT * FROM products WHERE id = ?',
      [product_id]
    )

    if (!product) {
      throw new Error('商品不存在')
    }

    if (product.stock < quantity) {
      throw new Error('库存不足')
    }

    const orderNumber = generateOrderNumber()

    const subtotal = product.price * quantity
    const shippingFee = delivery_method === 'express' ? 10.0 : 5.0
    const totalAmount = subtotal + shippingFee

    const [orderResult] = await connection.query(
      `
      INSERT INTO orders (order_number, user_id, total_amount, shipping_fee, 
        status, payment_method, delivery_method, shipping_address, remark)
      VALUES (?, ?, ?, ?, 'pending', ?, ?, ?, ?)
    `,
      [
        orderNumber,
        req.user.userId,
        totalAmount,
        shippingFee,
        payment_method,
        delivery_method,
        shipping_address,
        remark,
      ]
    )

    const orderId = orderResult.insertId

    await connection.query(
      `
      INSERT INTO order_items (order_id, product_id, product_name, product_image, quantity, price, subtotal)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `,
      [
        orderId,
        product.id,
        product.name,
        product.image_url,
        quantity,
        product.price,
        subtotal,
      ]
    )

    await connection.query(
      `
      INSERT INTO order_status_history (order_id, status, status_name)
      VALUES (?, 'pending', '订单已创建')
    `,
      [orderId]
    )

    await connection.query(
      'UPDATE products SET stock = stock - ?, sales_count = sales_count + ? WHERE id = ?',
      [quantity, quantity, product.id]
    )

    await connection.commit()

    sendResponse(res, 200, '下单成功', {
      order_id: orderId,
      order_number: orderNumber,
    })
  } catch (error) {
    await connection.rollback()
    handleError(res, error, error.message || '下单失败')
  } finally {
    connection.release()
  }
})

// 获取订单统计
app.get('/api/orders/count', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId

    const [[counts]] = await pool.query(
      `
      SELECT 
        COALESCE(SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END), 0) as to_pay,
        COALESCE(SUM(CASE WHEN status = 'processing' THEN 1 ELSE 0 END), 0) as to_ship,
        COALESCE(SUM(CASE WHEN status IN ('shipped', 'in_transit') THEN 1 ELSE 0 END), 0) as to_receive,
        COALESCE(SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END), 0) as to_review,
        COALESCE(SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END), 0) as in_transit,
        COALESCE(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 0) as cancelled
      FROM orders WHERE user_id = ?
    `,
      [userId]
    )

    const countsWithNumbers = {
      to_pay: parseInt(counts.to_pay) || 0,
      to_ship: parseInt(counts.to_ship) || 0,
      to_receive: parseInt(counts.to_receive) || 0,
      to_review: parseInt(counts.to_review) || 0,
      in_transit: parseInt(counts.in_transit) || 0,
      cancelled: parseInt(counts.cancelled) || 0,
    }

    sendResponse(res, 200, '获取成功', countsWithNumbers)
  } catch (error) {
    handleError(res, error, '获取订单统计失败')
  }
})

// ============================================
// 6. 新增：物流信息查询
// ============================================

app.get('/api/logistics/:orderId', authenticateToken, async (req, res) => {
  try {
    const { orderId } = req.params
    const userId = req.user.userId

    const [[order]] = await pool.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?',
      [orderId, userId]
    )

    if (!order) {
      return sendResponse(res, 404, '订单不存在')
    }

    if (!['shipped', 'in_transit', 'delivered'].includes(order.status)) {
      return sendResponse(res, 200, '订单暂无物流信息', {
        order_id: orderId,
        order_number: order.order_number,
        status: order.status,
        traces: [],
      })
    }

    const trackingNumber =
      order.tracking_number || `SF${Date.now().toString().slice(-10)}`

    const traces = generateLogisticsInfo(order.status)

    sendResponse(res, 200, '获取成功', {
      order_id: orderId,
      order_number: order.order_number,
      tracking_number: trackingNumber,
      carrier: '顺丰速运',
      status: order.status,
      traces: traces.reverse(),
    })
  } catch (error) {
    console.error('❌ 获取物流信息失败:', error)
    handleError(res, error, '获取物流信息失败')
  }
})

// ============================================
// 8. 新增：批量更新订单状态
// ============================================

app.post(
  '/api/orders/batch-update-status',
  authenticateToken,
  async (req, res) => {
    const connection = await pool.getConnection()

    try {
      await connection.beginTransaction()

      const { order_ids, status } = req.body
      const userId = req.user.userId

      if (!order_ids || !Array.isArray(order_ids) || order_ids.length === 0) {
        return sendResponse(res, 400, '请提供要更新的订单ID列表')
      }

      const validStatuses = Object.keys(ORDER_STATUS_FLOW)
      if (!validStatuses.includes(status)) {
        return sendResponse(res, 400, '无效的订单状态')
      }

      const results = []
      const errors = []

      for (const orderId of order_ids) {
        try {
          const [[order]] = await connection.query(
            'SELECT id, status, order_number FROM orders WHERE id = ? AND user_id = ?',
            [orderId, userId]
          )

          if (!order) {
            errors.push({ order_id: orderId, error: '订单不存在' })
            continue
          }

          const allowedNextStatuses = ORDER_STATUS_FLOW[order.status] || []
          if (!allowedNextStatuses.includes(status)) {
            errors.push({
              order_id: orderId,
              error: `订单状态不能从"${STATUS_NAMES[order.status]}"变更为"${STATUS_NAMES[status]}"`,
            })
            continue
          }

          await connection.query(
            'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?',
            [status, orderId]
          )

          await connection.query(
            'INSERT INTO order_status_history (order_id, status, status_name) VALUES (?, ?, ?)',
            [orderId, status, STATUS_NAMES[status]]
          )

          results.push({ order_id: orderId, success: true })
        } catch (error) {
          errors.push({ order_id: orderId, error: error.message })
        }
      }

      await connection.commit()

      sendResponse(res, 200, '批量更新完成', {
        success_count: results.length,
        error_count: errors.length,
        results,
        errors,
      })
    } catch (error) {
      await connection.rollback()
      console.error('❌ 批量更新订单状态失败:', error)
      handleError(res, error, '批量更新订单状态失败')
    } finally {
      connection.release()
    }
  }
)

// ============================================
// 9. 新增:订单数据统计
// ============================================

app.get('/api/orders/statistics', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId
    const { period = 'month' } = req.query

    let dateFilter = ''
    switch (period) {
      case 'day':
        dateFilter = 'DATE(created_at) = CURDATE()'
        break
      case 'week':
        dateFilter = 'YEARWEEK(created_at) = YEARWEEK(NOW())'
        break
      case 'month':
        dateFilter =
          'YEAR(created_at) = YEAR(NOW()) AND MONTH(created_at) = MONTH(NOW())'
        break
      case 'year':
        dateFilter = 'YEAR(created_at) = YEAR(NOW())'
        break
      default:
        dateFilter = '1=1'
    }

    const [[summary]] = await pool.query(
      `
      SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(CASE WHEN status != 'cancelled' THEN total_amount ELSE 0 END), 0) as total_amount,
        COALESCE(AVG(CASE WHEN status != 'cancelled' THEN total_amount ELSE NULL END), 0) as avg_amount
      FROM orders 
      WHERE user_id = ? AND ${dateFilter}
    `,
      [userId]
    )

    const [[statusCounts]] = await pool.query(
      `
      SELECT 
        SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
        SUM(CASE WHEN status = 'processing' THEN 1 ELSE 0 END) as processing,
        SUM(CASE WHEN status = 'shipped' THEN 1 ELSE 0 END) as shipped,
        SUM(CASE WHEN status = 'in_transit' THEN 1 ELSE 0 END) as in_transit,
        SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) as delivered,
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled
      FROM orders 
      WHERE user_id = ? AND ${dateFilter}
    `,
      [userId]
    )

    sendResponse(res, 200, '获取成功', {
      period,
      summary: {
        total_orders: parseInt(summary.total_orders),
        total_amount: parseFloat(summary.total_amount).toFixed(2),
        avg_amount: parseFloat(summary.avg_amount).toFixed(2),
      },
      status_counts: statusCounts,
    })
  } catch (error) {
    console.error('❌ 获取订单统计失败:', error)
    handleError(res, error, '获取订单统计失败')
  }
})

// ============================================
// 10. 收货地址路由
// ============================================

// 获取地址列表
app.get('/api/addresses', authenticateToken, async (req, res) => {
  try {
    const [addresses] = await pool.query(
      'SELECT * FROM addresses WHERE user_id = ? ORDER BY is_default DESC, created_at DESC',
      [req.user.userId]
    )

    sendResponse(res, 200, '获取成功', addresses)
  } catch (error) {
    handleError(res, error, '获取地址列表失败')
  }
})

// 添加地址
app.post('/api/addresses', authenticateToken, async (req, res) => {
  try {
    const {
      recipient_name,
      phone,
      region,
      detailed_address,
      label,
      is_default,
    } = req.body

    if (!recipient_name || !phone || !detailed_address) {
      return sendResponse(res, 400, '请填写完整的地址信息')
    }

    if (is_default) {
      await pool.query(
        'UPDATE addresses SET is_default = FALSE WHERE user_id = ?',
        [req.user.userId]
      )
    }

    const [result] = await pool.query(
      `
      INSERT INTO addresses (user_id, recipient_name, phone, region, detailed_address, label, is_default)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `,
      [
        req.user.userId,
        recipient_name,
        phone,
        region,
        detailed_address,
        label,
        is_default || false,
      ]
    )

    sendResponse(res, 200, '添加成功', {
      address_id: result.insertId,
    })
  } catch (error) {
    handleError(res, error, '添加地址失败')
  }
})

// 更新地址
app.put('/api/addresses/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const {
      recipient_name,
      phone,
      region,
      detailed_address,
      label,
      is_default,
    } = req.body

    const [[address]] = await pool.query(
      'SELECT * FROM addresses WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (!address) {
      return sendResponse(res, 404, '地址不存在')
    }

    if (is_default) {
      await pool.query(
        'UPDATE addresses SET is_default = FALSE WHERE user_id = ? AND id != ?',
        [req.user.userId, id]
      )
    }

    await pool.query(
      `
      UPDATE addresses 
      SET recipient_name = ?, phone = ?, region = ?, detailed_address = ?, label = ?, is_default = ?
      WHERE id = ? AND user_id = ?
    `,
      [
        recipient_name,
        phone,
        region,
        detailed_address,
        label,
        is_default || false,
        id,
        req.user.userId,
      ]
    )

    sendResponse(res, 200, '更新成功')
  } catch (error) {
    handleError(res, error, '更新地址失败')
  }
})

// 删除地址
app.delete('/api/addresses/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params

    const [result] = await pool.query(
      'DELETE FROM addresses WHERE id = ? AND user_id = ?',
      [id, req.user.userId]
    )

    if (result.affectedRows === 0) {
      return sendResponse(res, 404, '地址不存在')
    }

    sendResponse(res, 200, '删除成功')
  } catch (error) {
    handleError(res, error, '删除地址失败')
  }
})

// ============================================
// 11. 收藏路由
// ============================================

// 添加/取消收藏
app.post('/api/favorites', authenticateToken, async (req, res) => {
  try {
    const { product_id } = req.body

    if (!product_id) {
      return sendResponse(res, 400, '商品ID不能为空')
    }

    const [[product]] = await pool.query(
      'SELECT * FROM products WHERE id = ?',
      [product_id]
    )
    if (!product) {
      return sendResponse(res, 404, '商品不存在')
    }

    const [[existing]] = await pool.query(
      'SELECT * FROM favorites WHERE user_id = ? AND product_id = ?',
      [req.user.userId, product_id]
    )

    if (existing) {
      await pool.query(
        'DELETE FROM favorites WHERE user_id = ? AND product_id = ?',
        [req.user.userId, product_id]
      )
      return sendResponse(res, 200, '已取消收藏', { is_favorite: false })
    } else {
      await pool.query(
        'INSERT INTO favorites (user_id, product_id) VALUES (?, ?)',
        [req.user.userId, product_id]
      )
      return sendResponse(res, 200, '收藏成功', { is_favorite: true })
    }
  } catch (error) {
    handleError(res, error, '操作失败')
  }
})

// 获取收藏列表
app.get('/api/favorites', authenticateToken, async (req, res) => {
  try {
    const { page = 1, page_size = 20 } = req.query
    const offset = (page - 1) * page_size

    const [favorites] = await pool.query(
      `
      SELECT p.*, f.created_at as favorite_date, TRUE as is_favorite
      FROM favorites f
      JOIN products p ON f.product_id = p.id
      WHERE f.user_id = ?
      ORDER BY f.created_at DESC
      LIMIT ? OFFSET ?
    `,
      [req.user.userId, parseInt(page_size), offset]
    )

    const [[{ total }]] = await pool.query(
      'SELECT COUNT(*) as total FROM favorites WHERE user_id = ?',
      [req.user.userId]
    )

    sendResponse(res, 200, '获取成功', {
      total,
      page: parseInt(page),
      page_size: parseInt(page_size),
      products: favorites,
    })
  } catch (error) {
    handleError(res, error, '获取收藏列表失败')
  }
})

// ============================================
// 12. 评价路由
// ============================================

// 添加商品评价
app.post('/api/reviews', authenticateToken, async (req, res) => {
  try {
    const { product_id, order_id, rating, comment, images } = req.body

    if (!product_id || !rating) {
      return sendResponse(res, 400, '商品ID和评分不能为空')
    }

    if (rating < 1 || rating > 5) {
      return sendResponse(res, 400, '评分必须在1-5之间')
    }

    if (order_id) {
      const [[orderItem]] = await pool.query(
        `
        SELECT oi.* FROM order_items oi
        JOIN orders o ON oi.order_id = o.id
        WHERE o.user_id = ? AND oi.product_id = ? AND o.id = ?
      `,
        [req.user.userId, product_id, order_id]
      )

      if (!orderItem) {
        return sendResponse(res, 400, '您未在此订单中购买过此商品')
      }

      const [[existingReview]] = await pool.query(
        'SELECT * FROM reviews WHERE user_id = ? AND product_id = ? AND order_id = ?',
        [req.user.userId, product_id, order_id]
      )

      if (existingReview) {
        return sendResponse(res, 400, '您已评价过此商品')
      }
    }

    const [result] = await pool.query(
      `
      INSERT INTO reviews (user_id, product_id, order_id, rating, comment, images)
      VALUES (?, ?, ?, ?, ?, ?)
    `,
      [
        req.user.userId,
        product_id,
        order_id || null,
        rating,
        comment || null,
        images ? JSON.stringify(images) : null,
      ]
    )

    await pool.query(
      `
      UPDATE products p
      SET rating = (SELECT AVG(rating) FROM reviews WHERE product_id = p.id),
          review_count = (SELECT COUNT(*) FROM reviews WHERE product_id = p.id)
      WHERE id = ?
    `,
      [product_id]
    )

    sendResponse(res, 200, '评价成功', {
      review_id: result.insertId,
    })
  } catch (error) {
    handleError(res, error, '评价失败')
  }
})

// 评价点赞/取消点赞
app.post('/api/reviews/:id/like', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.user.userId

    // 检查评价是否存在
    const [[review]] = await pool.query('SELECT * FROM reviews WHERE id = ?', [
      id,
    ])

    if (!review) {
      return sendResponse(res, 404, '评价不存在')
    }

    // 检查用户是否已经对该评价有操作
    const [[existingLike]] = await pool.query(
      'SELECT * FROM review_likes WHERE review_id = ? AND user_id = ?',
      [id, userId]
    )

    let action = ''
    let likesChange = 0
    let dislikesChange = 0

    if (existingLike) {
      if (existingLike.type === 1) {
        // 已经点赞，取消点赞
        await pool.query(
          'DELETE FROM review_likes WHERE review_id = ? AND user_id = ?',
          [id, userId]
        )
        likesChange = -1
        action = 'cancel_like'
      } else {
        // 已经踩，改为点赞
        await pool.query(
          'UPDATE review_likes SET type = 1 WHERE review_id = ? AND user_id = ?',
          [id, userId]
        )
        likesChange = 1
        dislikesChange = -1
        action = 'like'
      }
    } else {
      // 新增点赞
      await pool.query(
        'INSERT INTO review_likes (review_id, user_id, type) VALUES (?, ?, 1)',
        [id, userId]
      )
      likesChange = 1
      action = 'like'
    }

    // 更新评价表的统计数据
    await pool.query(
      'UPDATE reviews SET likes = likes + ?, dislikes = dislikes + ? WHERE id = ?',
      [likesChange, dislikesChange, id]
    )

    // 获取更新后的数据
    const [[updatedReview]] = await pool.query(
      'SELECT likes, dislikes FROM reviews WHERE id = ?',
      [id]
    )

    const message =
      action === 'cancel_like'
        ? '已取消点赞'
        : action === 'like'
          ? '点赞成功'
          : '操作成功'

    sendResponse(res, 200, message, {
      likes: updatedReview.likes,
      dislikes: updatedReview.dislikes,
      userAction: action === 'cancel_like' ? null : 1, // 1=点赞, -1=踩, null=无操作
    })
  } catch (error) {
    handleError(res, error, '点赞失败')
  }
})

// 评价踩/取消踩
app.post('/api/reviews/:id/dislike', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params
    const userId = req.user.userId

    // 检查评价是否存在
    const [[review]] = await pool.query('SELECT * FROM reviews WHERE id = ?', [
      id,
    ])

    if (!review) {
      return sendResponse(res, 404, '评价不存在')
    }

    // 检查用户是否已经对该评价有操作
    const [[existingLike]] = await pool.query(
      'SELECT * FROM review_likes WHERE review_id = ? AND user_id = ?',
      [id, userId]
    )

    let action = ''
    let likesChange = 0
    let dislikesChange = 0

    if (existingLike) {
      if (existingLike.type === -1) {
        // 已经踩，取消踩
        await pool.query(
          'DELETE FROM review_likes WHERE review_id = ? AND user_id = ?',
          [id, userId]
        )
        dislikesChange = -1
        action = 'cancel_dislike'
      } else {
        // 已经点赞，改为踩
        await pool.query(
          'UPDATE review_likes SET type = -1 WHERE review_id = ? AND user_id = ?',
          [id, userId]
        )
        likesChange = -1
        dislikesChange = 1
        action = 'dislike'
      }
    } else {
      // 新增踩
      await pool.query(
        'INSERT INTO review_likes (review_id, user_id, type) VALUES (?, ?, -1)',
        [id, userId]
      )
      dislikesChange = 1
      action = 'dislike'
    }

    // 更新评价表的统计数据
    await pool.query(
      'UPDATE reviews SET likes = likes + ?, dislikes = dislikes + ? WHERE id = ?',
      [likesChange, dislikesChange, id]
    )

    // 获取更新后的数据
    const [[updatedReview]] = await pool.query(
      'SELECT likes, dislikes FROM reviews WHERE id = ?',
      [id]
    )

    const message =
      action === 'cancel_dislike'
        ? '已取消'
        : action === 'dislike'
          ? '操作成功'
          : '操作成功'

    sendResponse(res, 200, message, {
      likes: updatedReview.likes,
      dislikes: updatedReview.dislikes,
      userAction: action === 'cancel_dislike' ? null : -1, // 1=点赞, -1=踩, null=无操作
    })
  } catch (error) {
    handleError(res, error, '操作失败')
  }
})

// 获取商品评价列表
app.get('/api/products/:id/reviews', async (req, res) => {
  try {
    const { id } = req.params
    const { page = 1, page_size = 20, rating_filter } = req.query
    const offset = (page - 1) * page_size

    // 从请求头获取用户ID（如果已登录）
    const token = req.headers.authorization?.split(' ')[1]
    let currentUserId = null

    if (token) {
      try {
        const decoded = jwt.verify(token, JWT_SECRET)
        currentUserId = decoded.userId
      } catch {
        // Token无效或过期，继续作为未登录用户
      }
    }

    let query = `
      SELECT r.*, u.username as user_name, u.avatar as user_avatar
      FROM reviews r
      JOIN users u ON r.user_id = u.id
      WHERE r.product_id = ?
    `
    const params = [id]

    if (rating_filter) {
      query += ' AND r.rating = ?'
      params.push(rating_filter)
    }

    query += ' ORDER BY r.created_at DESC LIMIT ? OFFSET ?'
    params.push(parseInt(page_size), offset)

    const [reviews] = await pool.query(query, params)

    // 如果用户已登录，获取用户对这些评论的点赞/踩状态
    if (currentUserId && reviews.length > 0) {
      const reviewIds = reviews.map(r => r.id)
      const [userLikes] = await pool.query(
        `SELECT review_id, type FROM review_likes 
         WHERE user_id = ? AND review_id IN (?)`,
        [currentUserId, reviewIds]
      )

      // 创建一个映射
      const likesMap = {}
      userLikes.forEach(like => {
        likesMap[like.review_id] = like.type
      })

      // 为每条评论添加用户的操作状态
      reviews.forEach(review => {
        review.userAction = likesMap[review.id] || null
      })
    } else {
      // 未登录用户，所有评论的userAction都为null
      reviews.forEach(review => {
        review.userAction = null
      })
    }

    const [[stats]] = await pool.query(
      `
      SELECT 
        COUNT(*) as total,
        AVG(rating) as avg_rating,
        SUM(CASE WHEN rating = 5 THEN 1 ELSE 0 END) as five_star,
        SUM(CASE WHEN rating = 4 THEN 1 ELSE 0 END) as four_star,
        SUM(CASE WHEN rating = 3 THEN 1 ELSE 0 END) as three_star,
        SUM(CASE WHEN rating = 2 THEN 1 ELSE 0 END) as two_star,
        SUM(CASE WHEN rating = 1 THEN 1 ELSE 0 END) as one_star
      FROM reviews WHERE product_id = ?
    `,
      [id]
    )

    sendResponse(res, 200, '获取成功', {
      reviews,
      stats,
      page: parseInt(page),
      page_size: parseInt(page_size),
    })
  } catch (error) {
    handleError(res, error, '获取评价列表失败')
  }
})

// ============================================
// 13. 用户中心路由
// ============================================

// 获取用户信息
app.get('/api/user/profile', authenticateToken, async (req, res) => {
  try {
    const [[user]] = await pool.query(
      'SELECT id, username, phone, avatar, member_since, balance, membership_level FROM users WHERE id = ?',
      [req.user.userId]
    )

    if (!user) {
      return sendResponse(res, 404, '用户不存在')
    }

    const [[orderStats]] = await pool.query(
      `
      SELECT 
        COUNT(*) as total_orders,
        SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as to_pay,
        SUM(CASE WHEN status = 'processing' THEN 1 ELSE 0 END) as to_ship,
        SUM(CASE WHEN status IN ('shipped', 'in_transit') THEN 1 ELSE 0 END) as to_receive,
        SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) as to_review,
        COALESCE(SUM(total_amount), 0) as total_spent
      FROM orders WHERE user_id = ?
    `,
      [req.user.userId]
    )

    const [[{ favorite_count }]] = await pool.query(
      'SELECT COUNT(*) as favorite_count FROM favorites WHERE user_id = ?',
      [req.user.userId]
    )

    sendResponse(res, 200, '获取成功', {
      user,
      order_stats: orderStats,
      favorite_count,
    })
  } catch (error) {
    handleError(res, error, '获取用户信息失败')
  }
})

// 更新用户信息
app.put('/api/user/profile', authenticateToken, async (req, res) => {
  try {
    const { username, phone, avatar } = req.body

    const updates = []
    const params = []

    if (username) {
      updates.push('username = ?')
      params.push(username)
    }
    if (phone) {
      updates.push('phone = ?')
      params.push(phone)
    }
    if (avatar) {
      updates.push('avatar = ?')
      params.push(avatar)
    }

    if (updates.length === 0) {
      return sendResponse(res, 400, '没有需要更新的信息')
    }

    params.push(req.user.userId)

    await pool.query(
      `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
      params
    )

    sendResponse(res, 200, '更新成功')
  } catch (error) {
    handleError(res, error, '更新用户信息失败')
  }
})

// 修改密码
app.put('/api/user/change-password', authenticateToken, async (req, res) => {
  try {
    const { old_password, new_password, confirm_password } = req.body

    if (!old_password || !new_password || !confirm_password) {
      return sendResponse(res, 400, '请填写完整信息')
    }

    if (new_password !== confirm_password) {
      return sendResponse(res, 400, '两次输入的新密码不一致')
    }

    const [[user]] = await pool.query('SELECT * FROM users WHERE id = ?', [
      req.user.userId,
    ])

    const isPasswordValid = await bcrypt.compare(old_password, user.password)
    if (!isPasswordValid) {
      return sendResponse(res, 401, '旧密码错误')
    }

    const hashedPassword = await bcrypt.hash(new_password, 10)

    await pool.query('UPDATE users SET password = ? WHERE id = ?', [
      hashedPassword,
      req.user.userId,
    ])

    sendResponse(res, 200, '密码修改成功')
  } catch (error) {
    handleError(res, error, '修改密码失败')
  }
})

// ============================================
// 14. 充值系统路由
// ============================================

// 获取充值金额配置
app.get('/api/recharge/amounts', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT amount, bonus_amount, is_active, sort_order 
      FROM recharge_amounts 
      WHERE is_active = TRUE 
      ORDER BY sort_order ASC
    `)

    sendResponse(res, 200, '获取成功', rows)
  } catch (error) {
    handleError(res, error, '获取充值金额配置失败')
  }
})

// 创建充值订单
app.post('/api/recharge/create', authenticateToken, async (req, res) => {
  try {
    const { amount, payment_method } = req.body
    const userId = req.user.userId

    // 验证充值金额
    const [amountConfig] = await pool.query(
      `
      SELECT bonus_amount FROM recharge_amounts 
      WHERE amount = ? AND is_active = TRUE
    `,
      [amount]
    )

    if (amountConfig.length === 0) {
      return sendResponse(res, 400, '无效的充值金额')
    }

    const bonusAmount = parseFloat(amountConfig[0].bonus_amount) || 0
    const totalAmount = parseFloat(amount) + bonusAmount

    // 创建充值记录
    const [result] = await pool.query(
      `
      INSERT INTO recharge_records 
      (user_id, amount, bonus_amount, total_amount, payment_method, payment_status) 
      VALUES (?, ?, ?, ?, ?, 'pending')
    `,
      [userId, amount, bonusAmount, totalAmount, payment_method]
    )

    const rechargeId = result.insertId

    // 生成支付参数（这里需要根据实际支付接口调整）
    const paymentData = {
      recharge_id: rechargeId,
      amount: amount,
      total_amount: totalAmount,
      payment_method: payment_method,
      // 这里应该调用第三方支付接口获取支付参数
      payment_url: `https://payment.example.com/pay?amount=${amount}&method=${payment_method}&order_id=${rechargeId}`,
    }

    sendResponse(res, 200, '充值订单创建成功', paymentData)
  } catch (error) {
    handleError(res, error, '创建充值订单失败')
  }
})

// 确认充值支付
app.post('/api/recharge/confirm', authenticateToken, async (req, res) => {
  try {
    const { recharge_id, transaction_id, payment_status } = req.body
    const userId = req.user.userId

    // 更新充值记录状态
    const [result] = await pool.query(
      `
      UPDATE recharge_records 
      SET payment_status = ?, transaction_id = ?, updated_at = NOW()
      WHERE id = ? AND user_id = ?
    `,
      [payment_status, transaction_id, recharge_id, userId]
    )

    if (result.affectedRows === 0) {
      return sendResponse(res, 404, '充值记录不存在')
    }

    // 如果支付成功，触发器会自动处理余额更新
    if (payment_status === 'success') {
      // 获取充值信息
      const [rechargeInfo] = await pool.query(
        `
        SELECT amount, bonus_amount, total_amount 
        FROM recharge_records 
        WHERE id = ?
      `,
        [recharge_id]
      )

      sendResponse(res, 200, '充值成功', {
        recharge_id: recharge_id,
        amount: rechargeInfo[0].amount,
        bonus_amount: rechargeInfo[0].bonus_amount,
        total_amount: rechargeInfo[0].total_amount,
      })
    } else {
      sendResponse(res, 200, '支付状态已更新', { payment_status })
    }
  } catch (error) {
    handleError(res, error, '确认充值支付失败')
  }
})

// 获取充值记录
app.get('/api/recharge/records', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId
    const {
      page = 1,
      limit = 10,
      status, // 筛选状态: success, pending, failed
      start_date, // 开始日期
      end_date, // 结束日期
      sort = 'desc', // 排序: desc, asc
    } = req.query

    const offset = (page - 1) * limit

    // 构建WHERE条件
    let whereClause = 'WHERE user_id = ?'
    const params = [userId]

    // 状态筛选
    if (status) {
      whereClause += ' AND payment_status = ?'
      params.push(status)
    }

    // 日期范围筛选
    if (start_date) {
      whereClause += ' AND created_at >= ?'
      params.push(start_date)
    }
    if (end_date) {
      whereClause += ' AND created_at <= ?'
      params.push(end_date)
    }

    // 排序方向
    const orderDirection = sort.toLowerCase() === 'asc' ? 'ASC' : 'DESC'

    // 查询记录
    const [rows] = await pool.query(
      `
      SELECT id, amount, bonus_amount, total_amount, payment_method, 
             payment_status, transaction_id, 
             CAST(DATE_FORMAT(created_at, '%Y-%m-%d %H:%i:%s') AS CHAR) as created_at,
             CAST(DATE_FORMAT(updated_at, '%Y-%m-%d %H:%i:%s') AS CHAR) as updated_at
      FROM recharge_records 
      ${whereClause}
      ORDER BY recharge_records.created_at ${orderDirection}
      LIMIT ? OFFSET ?
    `,
      [...params, parseInt(limit), offset]
    )

    // 查询总数
    const [countResult] = await pool.query(
      `
      SELECT COUNT(*) as total FROM recharge_records ${whereClause}
    `,
      params
    )

    // 查询统计信息
    const [statsResult] = await pool.query(
      `
      SELECT 
        COUNT(*) as total_count,
        SUM(CASE WHEN payment_status = 'success' THEN total_amount ELSE 0 END) as total_recharged,
        SUM(CASE WHEN payment_status = 'success' THEN bonus_amount ELSE 0 END) as total_bonus,
        SUM(CASE WHEN payment_status = 'success' THEN 1 ELSE 0 END) as success_count,
        SUM(CASE WHEN payment_status = 'pending' THEN 1 ELSE 0 END) as pending_count,
        SUM(CASE WHEN payment_status = 'failed' THEN 1 ELSE 0 END) as failed_count
      FROM recharge_records 
      WHERE user_id = ?
    `,
      [userId]
    )

    const stats = statsResult[0]

    // 确保时间字段是字符串格式，避免 JSON 序列化时转换为 ISO 格式
    const formattedRows = rows.map(row => ({
      ...row,
      // 如果 created_at 是 Date 对象，转换为格式化字符串
      created_at:
        typeof row.created_at === 'string'
          ? row.created_at
          : row.created_at?.toISOString?.() || row.created_at,
      updated_at:
        typeof row.updated_at === 'string'
          ? row.updated_at
          : row.updated_at?.toISOString?.() || row.updated_at,
    }))

    sendResponse(res, 200, '获取成功', {
      records: formattedRows,
      total: countResult[0].total,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: countResult[0].total,
        pages: Math.ceil(countResult[0].total / limit),
      },
      statistics: {
        total_count: stats.total_count || 0,
        total_recharged: parseFloat(stats.total_recharged) || 0,
        total_bonus: parseFloat(stats.total_bonus) || 0,
        success_count: stats.success_count || 0,
        pending_count: stats.pending_count || 0,
        failed_count: stats.failed_count || 0,
      },
    })
  } catch (error) {
    handleError(res, error, '获取充值记录失败')
  }
})

// 获取单个充值记录详情
app.get('/api/recharge/records/:id', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId
    const { id } = req.params

    const [[record]] = await pool.query(
      `
      SELECT 
        r.id,
        r.user_id,
        r.amount,
        r.bonus_amount,
        r.total_amount,
        r.payment_method,
        r.payment_status,
        r.transaction_id,
        CAST(DATE_FORMAT(r.created_at, '%Y-%m-%d %H:%i:%s') AS CHAR) as created_at,
        CAST(DATE_FORMAT(r.updated_at, '%Y-%m-%d %H:%i:%s') AS CHAR) as updated_at,
        u.username,
        u.balance as current_balance
      FROM recharge_records r
      LEFT JOIN users u ON r.user_id = u.id
      WHERE r.id = ? AND r.user_id = ?
    `,
      [id, userId]
    )

    if (!record) {
      return sendResponse(res, 404, '充值记录不存在')
    }

    // 如果是成功的充值，查找对应的余额变动记录
    if (record.payment_status === 'success') {
      const [[transaction]] = await pool.query(
        `
        SELECT id, amount, balance_before, balance_after, description, created_at
        FROM balance_transactions
        WHERE user_id = ? AND related_id = ? AND transaction_type = 'recharge'
        ORDER BY created_at DESC
        LIMIT 1
      `,
        [userId, id]
      )

      if (transaction) {
        record.balance_transaction = transaction
      }
    }

    sendResponse(res, 200, '获取成功', record)
  } catch (error) {
    handleError(res, error, '获取充值记录详情失败')
  }
})

// 获取充值统计汇总
app.get('/api/recharge/summary', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId
    const { period = 'all' } = req.query // all, today, week, month, year

    let dateCondition = ''
    if (period === 'today') {
      dateCondition = 'AND DATE(created_at) = CURDATE()'
    } else if (period === 'week') {
      dateCondition = 'AND created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)'
    } else if (period === 'month') {
      dateCondition = 'AND created_at >= DATE_SUB(NOW(), INTERVAL 1 MONTH)'
    } else if (period === 'year') {
      dateCondition = 'AND created_at >= DATE_SUB(NOW(), INTERVAL 1 YEAR)'
    }

    const [[summary]] = await pool.query(
      `
      SELECT 
        COUNT(*) as total_records,
        SUM(CASE WHEN payment_status = 'success' THEN 1 ELSE 0 END) as success_count,
        SUM(CASE WHEN payment_status = 'pending' THEN 1 ELSE 0 END) as pending_count,
        SUM(CASE WHEN payment_status = 'failed' THEN 1 ELSE 0 END) as failed_count,
        SUM(CASE WHEN payment_status = 'success' THEN amount ELSE 0 END) as total_amount,
        SUM(CASE WHEN payment_status = 'success' THEN bonus_amount ELSE 0 END) as total_bonus,
        SUM(CASE WHEN payment_status = 'success' THEN total_amount ELSE 0 END) as total_received,
        MAX(CASE WHEN payment_status = 'success' THEN total_amount ELSE 0 END) as max_recharge,
        MIN(CASE WHEN payment_status = 'success' AND total_amount > 0 THEN total_amount ELSE NULL END) as min_recharge,
        AVG(CASE WHEN payment_status = 'success' AND total_amount > 0 THEN total_amount ELSE NULL END) as avg_recharge
      FROM recharge_records
      WHERE user_id = ? ${dateCondition}
    `,
      [userId]
    )

    // 获取支付方式分布
    const [paymentMethodStats] = await pool.query(
      `
      SELECT 
        payment_method,
        COUNT(*) as count,
        SUM(CASE WHEN payment_status = 'success' THEN total_amount ELSE 0 END) as total_amount
      FROM recharge_records
      WHERE user_id = ? AND payment_status = 'success' ${dateCondition}
      GROUP BY payment_method
      ORDER BY total_amount DESC
    `,
      [userId]
    )

    // 获取最近的充值记录
    const [recentRecords] = await pool.query(
      `
      SELECT id, amount, bonus_amount, total_amount, payment_method, payment_status, created_at
      FROM recharge_records
      WHERE user_id = ? ${dateCondition}
      ORDER BY created_at DESC
      LIMIT 5
    `,
      [userId]
    )

    sendResponse(res, 200, '获取成功', {
      period,
      summary: {
        total_records: summary.total_records || 0,
        success_count: summary.success_count || 0,
        pending_count: summary.pending_count || 0,
        failed_count: summary.failed_count || 0,
        total_amount: parseFloat(summary.total_amount) || 0,
        total_bonus: parseFloat(summary.total_bonus) || 0,
        total_received: parseFloat(summary.total_received) || 0,
        max_recharge: parseFloat(summary.max_recharge) || 0,
        min_recharge: parseFloat(summary.min_recharge) || 0,
        avg_recharge: parseFloat(summary.avg_recharge) || 0,
      },
      payment_methods: paymentMethodStats,
      recent_records: recentRecords,
    })
  } catch (error) {
    handleError(res, error, '获取充值统计失败')
  }
})

// 获取余额变动记录
app.get('/api/recharge/transactions', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId
    const { page = 1, limit = 10, type } = req.query
    const offset = (page - 1) * limit

    let whereClause = 'WHERE user_id = ?'
    const params = [userId]

    if (type) {
      whereClause += ' AND transaction_type = ?'
      params.push(type)
    }

    params.push(parseInt(limit), offset)

    const [rows] = await pool.query(
      `
      SELECT id, transaction_type, amount, balance_before, balance_after, 
             related_id, description, created_at
      FROM balance_transactions 
      ${whereClause}
      ORDER BY created_at DESC 
      LIMIT ? OFFSET ?
    `,
      params
    )

    const [countResult] = await pool.query(
      `
      SELECT COUNT(*) as total FROM balance_transactions ${whereClause}
    `,
      params.slice(0, -2)
    )

    sendResponse(res, 200, '获取成功', {
      transactions: rows,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: countResult[0].total,
        pages: Math.ceil(countResult[0].total / limit),
      },
    })
  } catch (error) {
    handleError(res, error, '获取余额变动记录失败')
  }
})

// 获取用户余额信息
app.get('/api/recharge/balance', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.userId

    const [rows] = await pool.query(
      `
      SELECT id, username, balance, membership_level, total_recharge, 
             discount_rate, benefits
      FROM v_user_balance_info 
      WHERE id = ?
    `,
      [userId]
    )

    if (rows.length === 0) {
      return sendResponse(res, 404, '用户不存在')
    }

    sendResponse(res, 200, '获取成功', rows[0])
  } catch (error) {
    handleError(res, error, '获取用户余额信息失败')
  }
})

// 获取用户会员折扣信息
app.get(
  '/api/user/membership-discount',
  authenticateToken,
  async (req, res) => {
    try {
      const userId = req.user.userId

      const [[userInfo]] = await pool.query(
        'SELECT membership_level FROM users WHERE id = ?',
        [userId]
      )

      if (!userInfo) {
        return sendResponse(res, 404, '用户不存在')
      }

      const [[membershipInfo]] = await pool.query(
        'SELECT level_name, discount_rate, benefits FROM membership_levels WHERE level_name = ?',
        [userInfo.membership_level || '普通会员']
      )

      const discountInfo = {
        membership_level: userInfo.membership_level || '普通会员',
        discount_rate: membershipInfo?.discount_rate || 1.0,
        benefits: membershipInfo?.benefits || '基础购物体验',
        discount_percentage: Math.round(
          (1 - (membershipInfo?.discount_rate || 1.0)) * 100
        ),
      }

      sendResponse(res, 200, '获取成功', discountInfo)
    } catch (error) {
      handleError(res, error, '获取会员折扣信息失败')
    }
  }
)

// 获取会员等级信息
app.get('/api/recharge/membership-levels', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT level_name, level_icon, min_amount, discount_rate, benefits
      FROM membership_levels 
      ORDER BY min_amount ASC
    `)

    sendResponse(res, 200, '获取成功', rows)
  } catch (error) {
    handleError(res, error, '获取会员等级信息失败')
  }
})

// 使用余额支付订单
app.post(
  '/api/recharge/pay-with-balance',
  authenticateToken,
  async (req, res) => {
    const connection = await pool.getConnection()

    try {
      const { order_id, amount, description } = req.body
      const userId = req.user.userId

      // 开始事务
      await connection.beginTransaction()

      try {
        // 调用存储过程处理余额支付
        const [result] = await connection.query(
          `
        CALL sp_process_balance_payment(?, ?, ?, ?)
      `,
          [userId, amount, order_id, description]
        )

        // 更新订单支付状态
        await connection.query(
          `
        UPDATE orders 
        SET payment_status = 'paid', payment_method = 'balance', updated_at = NOW()
        WHERE id = ? AND user_id = ?
      `,
          [order_id, userId]
        )

        await connection.commit()

        sendResponse(res, 200, '支付成功', {
          order_id: order_id,
          paid_amount: amount,
          payment_method: 'balance',
          balance_after: result[0][0].balance_after,
        })
      } catch (error) {
        await connection.rollback()
        throw error
      }
    } catch (error) {
      if (error.message === '余额不足') {
        sendResponse(res, 400, '余额不足')
      } else {
        handleError(res, error, '余额支付失败')
      }
    } finally {
      connection.release()
    }
  }
)

// 申请退款
app.post('/api/recharge/refund', authenticateToken, async (req, res) => {
  const connection = await pool.getConnection()

  try {
    const { transaction_id, amount, reason } = req.body
    const userId = req.user.userId

    // 验证交易记录
    const [transaction] = await pool.query(
      `
      SELECT id, amount, transaction_type, related_id
      FROM balance_transactions 
      WHERE id = ? AND user_id = ? AND transaction_type = 'purchase'
    `,
      [transaction_id, userId]
    )

    if (transaction.length === 0) {
      return sendResponse(res, 404, '交易记录不存在')
    }

    const refundAmount = Math.min(amount, Math.abs(transaction[0].amount))

    // 开始事务
    await connection.beginTransaction()

    try {
      // 增加用户余额
      await connection.query(
        `
        UPDATE users SET balance = balance + ? WHERE id = ?
      `,
        [refundAmount, userId]
      )

      // 记录退款交易
      await connection.query(
        `
        INSERT INTO balance_transactions 
        (user_id, transaction_type, amount, balance_before, balance_after, 
         related_id, description)
        VALUES (?, 'refund', ?, 
                (SELECT balance - ? FROM users WHERE id = ?),
                (SELECT balance FROM users WHERE id = ?),
                ?, ?)
      `,
        [
          userId,
          refundAmount,
          refundAmount,
          userId,
          userId,
          transaction_id,
          `退款: ${reason || '用户申请退款'}`,
        ]
      )

      await connection.commit()

      sendResponse(res, 200, '退款成功', {
        refund_amount: refundAmount,
        transaction_id: transaction_id,
      })
    } catch (error) {
      await connection.rollback()
      throw error
    }
  } catch (error) {
    handleError(res, error, '退款失败')
  } finally {
    connection.release()
  }
})

// ============================================
// 15. 系统管理路由
// ============================================

// 获取系统统计信息
app.get('/api/admin/stats', authenticateToken, authenticateAdmin, async (req, res) => {
  try {
    const [[{ total_users }]] = await pool.query(
      'SELECT COUNT(*) as total_users FROM users'
    )

    const [[{ total_products }]] = await pool.query(
      'SELECT COUNT(*) as total_products FROM products'
    )

    const [[{ total_orders }]] = await pool.query(
      'SELECT COUNT(*) as total_orders FROM orders'
    )

    const [[{ total_sales }]] = await pool.query(
      "SELECT COALESCE(SUM(total_amount), 0) as total_sales FROM orders WHERE status NOT IN ('cancelled', 'pending')"
    )

    sendResponse(res, 200, '获取成功', {
      productCount: total_products,
      orderCount: total_orders,
      userCount: total_users,
      totalRevenue: parseFloat(total_sales),
    })
  } catch (error) {
    handleError(res, error, '获取统计信息失败')
  }
})

// ============================================
// 健康检查和错误处理
// ============================================

// 健康检查接口
app.get('/api/health', async (req, res) => {
  try {
    await pool.query('SELECT 1')
    sendResponse(res, 200, '服务正常运行', {
      status: 'healthy',
      timestamp: new Date().toISOString(),
    })
  } catch {
    res.status(500).json({
      code: 500,
      message: '服务异常',
      status: 'unhealthy',
    })
  }
})

// ============================================
// 后台管理 API
// ============================================

// 后台统计数据（已合并到上方路由，此路由已注释）
// app.get(
//   '/api/admin/stats',
//   authenticateToken,
//   authenticateAdmin,
//   async (req, res) => {
//     try {
//       // 获取商品总数
//       const [productCount] = await pool.query(
//         'SELECT COUNT(*) as count FROM products'
//       )

//       // 获取订单总数
//       const [orderCount] = await pool.query(
//         'SELECT COUNT(*) as count FROM orders'
//       )

//       // 获取用户总数
//       const [userCount] = await pool.query(
//         'SELECT COUNT(*) as count FROM users'
//       )

//       // 获取总收入（统计所有非取消状态的订单）
//       const [revenue] = await pool.query(
//         "SELECT COALESCE(SUM(total_amount), 0) as total FROM orders WHERE status NOT IN ('cancelled', 'pending')"
//       )

//       sendResponse(res, 200, '获取统计数据成功', {
//         productCount: productCount[0].count,
//         orderCount: orderCount[0].count,
//         userCount: userCount[0].count,
//         totalRevenue: parseFloat(revenue[0].total),
//       })
//     } catch (error) {
//       console.error('获取统计数据失败:', error)
//       sendResponse(res, 500, '获取统计数据失败', null)
//     }
//   }
// )

// 获取商品列表（后台）
app.get(
  '/api/admin/products',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const {
        page = 1,
        pageSize = 10,
        keyword = '',
        category = '',
        sortProp = '',
        sortOrder = '',
      } = req.query

      let sql = `
      SELECT p.*, COALESCE(c.name, '未分类') as category 
      FROM products p 
      LEFT JOIN categories c ON p.category_id = c.id 
      WHERE 1=1
    `
      const params = []

      // 搜索功能
      if (keyword) {
        sql += ' AND p.name LIKE ?'
        params.push(`%${keyword}%`)
      }

      // 分类筛选
      if (category) {
        sql += ' AND c.name = ?'
        params.push(category)
      }

      // 排序（防止SQL注入，使用白名单）
      const allowedSortProps = ['id', 'price', 'stock', 'name', 'created_at']
      if (sortProp && sortOrder && allowedSortProps.includes(sortProp)) {
        const orderDirection = sortOrder === 'ascending' ? 'ASC' : 'DESC'
        sql += ` ORDER BY p.${sortProp} ${orderDirection}`
      } else {
        sql += ' ORDER BY p.id DESC'
      }

      // 分页
      const limit = parseInt(pageSize) || 10
      const pageNum = parseInt(page) || 1
      const offset = (pageNum - 1) * limit
      sql += ' LIMIT ? OFFSET ?'
      params.push(limit, offset)

      // 查询数据
      const [products] = await pool.query(sql, params)

      // 查询总数
      let countSql = `
        SELECT COUNT(*) as total 
        FROM products p 
        LEFT JOIN categories c ON p.category_id = c.id 
        WHERE 1=1
      `
      const countParams = []
      if (keyword) {
        countSql += ' AND p.name LIKE ?'
        countParams.push(`%${keyword}%`)
      }
      if (category) {
        countSql += ' AND c.name = ?'
        countParams.push(category)
      }
      const [countResult] = await pool.query(countSql, countParams)

      sendResponse(res, 200, '获取商品列表成功', {
        list: products,
        total: countResult[0].total,
        page: parseInt(page),
        pageSize: parseInt(pageSize),
      })
    } catch (error) {
      console.error('获取商品列表失败:', error)
      sendResponse(res, 500, '获取商品列表失败', null)
    }
  }
)

// 添加商品
app.post(
  '/api/admin/products',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const {
        name,
        category,
        price,
        stock,
        unit,
        imageUrl,
        description,
        status = 'active',
      } = req.body

      // 验证必填字段
      if (!name || !price || !stock || !unit || !imageUrl) {
        return sendResponse(res, 400, '缺少必填字段', null)
      }

      // 查找分类ID
      let categoryId = null
      if (category) {
        const [categories] = await pool.execute(
          'SELECT id FROM categories WHERE name = ?',
          [category]
        )
        if (categories.length > 0) {
          categoryId = categories[0].id
        }
      }

      // 插入商品
      const [result] = await pool.query(
        `INSERT INTO products 
      (category_id, name, description, price, stock, unit, image_url, status, created_at, updated_at) 
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())`,
        [
          categoryId,
          name,
          description || '',
          price,
          stock,
          unit,
          imageUrl,
          status,
        ]
      )

      sendResponse(res, 200, '添加商品成功', { id: result.insertId })
    } catch (error) {
      console.error('添加商品失败:', error)
      sendResponse(res, 500, '添加商品失败', null)
    }
  }
)

// 更新商品
app.put(
  '/api/admin/products/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params
      const {
        name,
        category,
        price,
        stock,
        unit,
        imageUrl,
        description,
        status,
      } = req.body

      // 查找分类ID
      let categoryId = null
      if (category) {
        const [categories] = await pool.query(
          'SELECT id FROM categories WHERE name = ?',
          [category]
        )
        if (categories.length > 0) {
          categoryId = categories[0].id
        }
      }

      // 更新商品
      const [result] = await pool.query(
        `UPDATE products 
      SET category_id = ?, name = ?, description = ?, price = ?, stock = ?, 
          unit = ?, image_url = ?, status = ?, updated_at = NOW() 
      WHERE id = ?`,
        [categoryId, name, description, price, stock, unit, imageUrl, status, id]
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '商品不存在', null)
      }

      sendResponse(res, 200, '更新商品成功', null)
    } catch (error) {
      console.error('更新商品失败:', error)
      sendResponse(res, 500, '更新商品失败', null)
    }
  }
)

// 删除商品
app.delete(
  '/api/admin/products/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      const [result] = await pool.query('DELETE FROM products WHERE id = ?', [
        id,
      ])

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '商品不存在', null)
      }

      sendResponse(res, 200, '删除商品成功', null)
    } catch (error) {
      console.error('删除商品失败:', error)
      sendResponse(res, 500, '删除商品失败', null)
    }
  }
)

// 获取订单列表（后台）
app.get(
  '/api/admin/orders',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { page = 1, pageSize = 10, keyword = '', status = '' } = req.query

      let sql = `
      SELECT o.*, u.username as user_name 
      FROM orders o 
      LEFT JOIN users u ON o.user_id = u.id 
      WHERE 1=1
    `
      const params = []

      // 搜索订单号
      if (keyword) {
        sql += ' AND o.order_number LIKE ?'
        params.push(`%${keyword}%`)
      }

      // 按状态筛选
      if (status) {
        sql += ' AND o.status = ?'
        params.push(status)
      }

      sql += ' ORDER BY o.created_at DESC'

      // 分页
      const limit = parseInt(pageSize) || 10
      const pageNum = parseInt(page) || 1
      const offset = (pageNum - 1) * limit
      sql += ' LIMIT ? OFFSET ?'
      params.push(limit, offset)

      // 查询订单
      const [orders] = await pool.query(sql, params)

      // 查询订单项目（order_items表已包含product_name和product_image字段）
      for (let order of orders) {
        const [items] = await pool.query(
          'SELECT * FROM order_items WHERE order_id = ?',
          [order.id]
        )
        order.items = items
      }

      // 查询总数
      let countSql = 'SELECT COUNT(*) as total FROM orders WHERE 1=1'
      const countParams = []
      if (keyword) {
        countSql += ' AND order_number LIKE ?'
        countParams.push(`%${keyword}%`)
      }
      if (status) {
        countSql += ' AND status = ?'
        countParams.push(status)
      }
      const [countResult] = await pool.query(countSql, countParams)

      sendResponse(res, 200, '获取订单列表成功', {
        list: orders,
        total: countResult[0].total,
        page: parseInt(page),
        pageSize: parseInt(pageSize),
      })
    } catch (error) {
      console.error('获取订单列表失败:', error)
      sendResponse(res, 500, '获取订单列表失败', null)
    }
  }
)

// 更新订单状态
app.put(
  '/api/admin/orders/:id/status',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params
      const { status } = req.body

      const [result] = await pool.query(
        'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?',
        [status, id]
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '订单不存在', null)
      }

      sendResponse(res, 200, '更新订单状态成功', null)
    } catch (error) {
      console.error('更新订单状态失败:', error)
      sendResponse(res, 500, '更新订单状态失败', null)
    }
  }
)

// 删除订单
app.delete(
  '/api/admin/orders/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      // 删除订单项
      await pool.query('DELETE FROM order_items WHERE order_id = ?', [id])
      
      // 删除订单状态历史
      await pool.query('DELETE FROM order_status_history WHERE order_id = ?', [id])
      
      // 删除订单
      const [result] = await pool.query('DELETE FROM orders WHERE id = ?', [id])

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '订单不存在', null)
      }

      sendResponse(res, 200, '删除订单成功', null)
    } catch (error) {
      console.error('删除订单失败:', error)
      sendResponse(res, 500, '删除订单失败', null)
    }
  }
)

// 添加用户
app.post(
  '/api/admin/users',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { username, password, nickname, phone, email, role = 'user', status = 'active' } = req.body

      // 验证必填字段
      if (!username || !password || !phone) {
        return sendResponse(res, 400, '用户名、密码和手机号不能为空', null)
      }

      // 检查用户名是否已存在
      const [existingUsers] = await pool.query(
        'SELECT id FROM users WHERE username = ? OR phone = ?',
        [username, phone]
      )

      if (existingUsers.length > 0) {
        return sendResponse(res, 400, '用户名或手机号已存在', null)
      }

      // 加密密码
      const bcrypt = require('bcryptjs')
      const hashedPassword = await bcrypt.hash(password, 10)

      // 插入用户
      const [result] = await pool.query(
        `INSERT INTO users 
        (username, password, phone, avatar, role, status, member_since, created_at, updated_at) 
        VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW(), NOW())`,
        [username, hashedPassword, phone, nickname || null, role, status]
      )

      sendResponse(res, 200, '添加用户成功', { id: result.insertId })
    } catch (error) {
      console.error('添加用户失败:', error)
      sendResponse(res, 500, '添加用户失败', null)
    }
  }
)

// 获取用户列表
app.get(
  '/api/admin/users',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { page = 1, pageSize = 10, keyword = '' } = req.query

      let sql =
        'SELECT id, username, phone, avatar, role, status, member_since as created_at FROM users WHERE 1=1'
      const params = []

      // 搜索
      if (keyword) {
        sql += ' AND (username LIKE ? OR phone LIKE ?)'
        params.push(`%${keyword}%`, `%${keyword}%`)
      }

      sql += ' ORDER BY id DESC'

      // 分页
      const limit = parseInt(pageSize) || 10
      const pageNum = parseInt(page) || 1
      const offset = (pageNum - 1) * limit
      sql += ' LIMIT ? OFFSET ?'
      params.push(limit, offset)

      const [users] = await pool.query(sql, params)

      // 查询总数
      let countSql = 'SELECT COUNT(*) as total FROM users WHERE 1=1'
      const countParams = []
      if (keyword) {
        countSql += ' AND (username LIKE ? OR phone LIKE ?)'
        countParams.push(`%${keyword}%`, `%${keyword}%`)
      }
      const [countResult] = await pool.query(countSql, countParams)

      sendResponse(res, 200, '获取用户列表成功', {
        list: users,
        total: countResult[0].total,
        page: parseInt(page),
        pageSize: parseInt(pageSize),
      })
    } catch (error) {
      console.error('获取用户列表失败:', error)
      sendResponse(res, 500, '获取用户列表失败', null)
    }
  }
)

// 更新用户信息
app.put(
  '/api/admin/users/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params
      const { nickname, phone, email, role, status } = req.body

      const updates = []
      const params = []

      if (nickname !== undefined) {
        updates.push('nickname = ?')
        params.push(nickname)
      }
      if (phone !== undefined) {
        updates.push('phone = ?')
        params.push(phone)
      }
      if (email !== undefined) {
        updates.push('email = ?')
        params.push(email)
      }
      if (role !== undefined) {
        updates.push('role = ?')
        params.push(role)
      }
      if (status !== undefined) {
        updates.push('status = ?')
        params.push(status)
      }

      if (updates.length === 0) {
        return sendResponse(res, 400, '没有需要更新的信息', null)
      }

      updates.push('updated_at = NOW()')
      params.push(id)

      const [result] = await pool.query(
        `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
        params
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '用户不存在', null)
      }

      sendResponse(res, 200, '更新用户成功', null)
    } catch (error) {
      console.error('更新用户失败:', error)
      sendResponse(res, 500, '更新用户失败', null)
    }
  }
)

// 删除用户
app.delete(
  '/api/admin/users/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      // 不能删除自己
      if (req.user.userId === parseInt(id)) {
        return sendResponse(res, 400, '不能删除自己的账户', null)
      }

      const [result] = await pool.query('DELETE FROM users WHERE id = ?', [id])

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '用户不存在', null)
      }

      sendResponse(res, 200, '删除用户成功', null)
    } catch (error) {
      console.error('删除用户失败:', error)
      sendResponse(res, 500, '删除用户失败', null)
    }
  }
)

// 禁用用户
app.put(
  '/api/admin/users/:id/disable',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      // 不能禁用自己
      if (req.user.userId === parseInt(id)) {
        return sendResponse(res, 400, '不能禁用自己的账户', null)
      }

      const [result] = await pool.query(
        "UPDATE users SET status = 'inactive', updated_at = NOW() WHERE id = ?",
        [id]
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '用户不存在', null)
      }

      sendResponse(res, 200, '禁用用户成功', null)
    } catch (error) {
      console.error('禁用用户失败:', error)
      sendResponse(res, 500, '禁用用户失败', null)
    }
  }
)

// 启用用户
app.put(
  '/api/admin/users/:id/enable',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      const [result] = await pool.query(
        "UPDATE users SET status = 'active', updated_at = NOW() WHERE id = ?",
        [id]
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '用户不存在', null)
      }

      sendResponse(res, 200, '启用用户成功', null)
    } catch (error) {
      console.error('启用用户失败:', error)
      sendResponse(res, 500, '启用用户失败', null)
    }
  }
)

// 获取评价列表（后台）
app.get(
  '/api/admin/reviews',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { page = 1, pageSize = 10, keyword = '', rating = '' } = req.query

      let sql = `
      SELECT r.*, p.name as product_name, u.username as user_name 
      FROM reviews r 
      LEFT JOIN products p ON r.product_id = p.id 
      LEFT JOIN users u ON r.user_id = u.id 
      WHERE 1=1
    `
      const params = []

      // 搜索商品名称
      if (keyword) {
        sql += ' AND p.name LIKE ?'
        params.push(`%${keyword}%`)
      }

      // 按评分筛选
      if (rating) {
        sql += ' AND r.rating = ?'
        params.push(parseInt(rating))
      }

      sql += ' ORDER BY r.created_at DESC'

      // 分页
      const limit = parseInt(pageSize) || 10
      const pageNum = parseInt(page) || 1
      const offset = (pageNum - 1) * limit
      sql += ' LIMIT ? OFFSET ?'
      params.push(limit, offset)

      const [reviews] = await pool.query(sql, params)

      // 查询总数
      let countSql =
        'SELECT COUNT(*) as total FROM reviews r LEFT JOIN products p ON r.product_id = p.id WHERE 1=1'
      const countParams = []
      if (keyword) {
        countSql += ' AND p.name LIKE ?'
        countParams.push(`%${keyword}%`)
      }
      if (rating) {
        countSql += ' AND r.rating = ?'
        countParams.push(parseInt(rating))
      }
      const [countResult] = await pool.query(countSql, countParams)

      sendResponse(res, 200, '获取评价列表成功', {
        list: reviews,
        total: countResult[0].total,
        page: parseInt(page),
        pageSize: parseInt(pageSize),
      })
    } catch (error) {
      console.error('获取评价列表失败:', error)
      sendResponse(res, 500, '获取评价列表失败', null)
    }
  }
)

// 更新评价
app.put(
  '/api/admin/reviews/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params
      const { content, rating } = req.body

      const updates = []
      const params = []

      if (content !== undefined) {
        updates.push('comment = ?')
        params.push(content)
      }
      if (rating !== undefined) {
        updates.push('rating = ?')
        params.push(rating)
      }

      if (updates.length === 0) {
        return sendResponse(res, 400, '没有需要更新的信息', null)
      }

      updates.push('updated_at = NOW()')
      params.push(id)

      const [result] = await pool.query(
        `UPDATE reviews SET ${updates.join(', ')} WHERE id = ?`,
        params
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '评价不存在', null)
      }

      sendResponse(res, 200, '更新评价成功', null)
    } catch (error) {
      console.error('更新评价失败:', error)
      sendResponse(res, 500, '更新评价失败', null)
    }
  }
)

// 删除评价
app.delete(
  '/api/admin/reviews/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      const [result] = await pool.query('DELETE FROM reviews WHERE id = ?', [
        id,
      ])

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '评价不存在', null)
      }

      sendResponse(res, 200, '删除评价成功', null)
    } catch (error) {
      console.error('删除评价失败:', error)
      sendResponse(res, 500, '删除评价失败', null)
    }
  }
)

// ============= 分类管理 =============
// 获取分类列表（后台）
app.get(
  '/api/admin/categories',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const [categories] = await pool.query(
        'SELECT * FROM categories ORDER BY sort_order ASC'
      )
      sendResponse(res, 200, '获取分类列表成功', { list: categories })
    } catch (error) {
      console.error('获取分类列表失败:', error)
      sendResponse(res, 500, '获取分类列表失败', null)
    }
  }
)

// 添加分类
app.post(
  '/api/admin/categories',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { name, name_en, icon, sort_order } = req.body

      if (!name) {
        return sendResponse(res, 400, '分类名称不能为空', null)
      }

      const [result] = await pool.query(
        `INSERT INTO categories (name, name_en, icon, sort_order, created_at) 
        VALUES (?, ?, ?, ?, NOW())`,
        [name, name_en || null, icon || null, sort_order || 0]
      )

      sendResponse(res, 200, '添加分类成功', { id: result.insertId })
    } catch (error) {
      console.error('添加分类失败:', error)
      sendResponse(res, 500, '添加分类失败', null)
    }
  }
)

// 更新分类
app.put(
  '/api/admin/categories/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params
      const { name, name_en, icon, sort_order } = req.body

      const updates = []
      const params = []

      if (name !== undefined) {
        updates.push('name = ?')
        params.push(name)
      }
      if (name_en !== undefined) {
        updates.push('name_en = ?')
        params.push(name_en)
      }
      if (icon !== undefined) {
        updates.push('icon = ?')
        params.push(icon)
      }
      if (sort_order !== undefined) {
        updates.push('sort_order = ?')
        params.push(sort_order)
      }

      if (updates.length === 0) {
        return sendResponse(res, 400, '没有需要更新的信息', null)
      }

      params.push(id)

      const [result] = await pool.query(
        `UPDATE categories SET ${updates.join(', ')} WHERE id = ?`,
        params
      )

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '分类不存在', null)
      }

      sendResponse(res, 200, '更新分类成功', null)
    } catch (error) {
      console.error('更新分类失败:', error)
      sendResponse(res, 500, '更新分类失败', null)
    }
  }
)

// 删除分类
app.delete(
  '/api/admin/categories/:id',
  authenticateToken,
  authenticateAdmin,
  async (req, res) => {
    try {
      const { id } = req.params

      // 检查是否有商品使用该分类
      const [products] = await pool.query(
        'SELECT COUNT(*) as count FROM products WHERE category_id = ?',
        [id]
      )

      if (products[0].count > 0) {
        return sendResponse(
          res,
          400,
          `无法删除分类，仍有 ${products[0].count} 个商品使用此分类`,
          null
        )
      }

      const [result] = await pool.query('DELETE FROM categories WHERE id = ?', [
        id,
      ])

      if (result.affectedRows === 0) {
        return sendResponse(res, 404, '分类不存在', null)
      }

      sendResponse(res, 200, '删除分类成功', null)
    } catch (error) {
      console.error('删除分类失败:', error)
      sendResponse(res, 500, '删除分类失败', null)
    }
  }
)

// 404处理
app.use((req, res) => {
  sendResponse(res, 404, '接口不存在')
})

// 全局错误处理
app.use((err, req, res) => {
  console.error('Unhandled error:', err)
  res.status(500).json({
    code: 500,
    message: '服务器内部错误',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined,
  })
})

// ============================================
// 启动服务器
// ============================================

app.listen(PORT, () => {
  console.log('='.repeat(60))
  console.log(`🚀 Fresh Harvest 电商系统后端服务已启动 (完整优化版)`)
  console.log(`📍 服务地址: http://localhost:${PORT}`)
  console.log(`⏰ 启动时间: ${new Date().toLocaleString('zh-CN')}`)
  console.log(`🌍 运行环境: ${process.env.NODE_ENV || 'development'}`)
  console.log('='.repeat(60))
  console.log('\n✅ 新增/优化的接口:\n')
  console.log('【订单管理 - 优化】')
  console.log(
    '  GET    /api/orders                     - ✨ 添加分页total和完整counts'
  )
  console.log('  PUT    /api/orders/:id/status          - ✨ 添加状态流转验证')
  console.log('  GET    /api/logistics/:orderId         - 🆕 获取物流信息')
  console.log('  GET    /api/orders/search              - 🆕 订单搜索')
  console.log('  POST   /api/orders/batch-update-status - 🆕 批量更新订单状态')
  console.log('  GET    /api/orders/statistics          - 🆕 订单数据统计')
  console.log('\n【充值系统 - 全新】')
  console.log('  GET    /api/recharge/amounts           - 🆕 获取充值金额配置')
  console.log('  POST   /api/recharge/create            - 🆕 创建充值订单')
  console.log('  POST   /api/recharge/confirm           - 🆕 确认充值支付')
  console.log(
    '  GET    /api/recharge/records           - 🆕 获取充值记录列表（支持筛选、排序、分页）'
  )
  console.log(
    '  GET    /api/recharge/records/:id       - 🆕 获取单个充值记录详情'
  )
  console.log(
    '  GET    /api/recharge/summary           - 🆕 获取充值统计汇总（支持时间段筛选）'
  )
  console.log('  GET    /api/recharge/transactions      - 🆕 获取余额变动记录')
  console.log('  GET    /api/recharge/balance           - 🆕 获取用户余额信息')
  console.log('  GET    /api/recharge/membership-levels - 🆕 获取会员等级信息')
  console.log('  POST   /api/recharge/pay-with-balance  - 🆕 使用余额支付订单')
  console.log('  POST   /api/recharge/refund            - 🆕 申请退款')
  console.log('\n💡 支持自动状态流转（前端调用 PUT /api/orders/:id/status）')
  console.log('💡 支持余额支付和会员等级自动升级')
  console.log('='.repeat(60) + '\n')
})

// 优雅关闭
// process.on('SIGTERM', async () => {
//   console.log('收到 SIGTERM 信号，正在优雅关闭服务器...')
//   await pool.end()
//   process.exit(0)
// })

// process.on('SIGINT', async () => {
//   console.log('\n收到 SIGINT 信号，正在优雅关闭服务器...')
//   await pool.end()
//   process.exit(0)
// })

// module.exports = app
