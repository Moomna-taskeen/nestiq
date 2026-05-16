const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { prisma } = require('../lib/prisma');

class AuthService {
  static async register(data) {
    const exists = await prisma.user.findUnique({ where: { email: data.email } });
    if (exists) throw new Error('Email already registered');

    const hashedPassword = await bcrypt.hash(data.password, 12);
    const user = await prisma.user.create({
      data: { ...data, password: hashedPassword }
    });

    return this.generateTokens(user.id, user.role);
  }

  static async login(email, pass) {
    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) throw new Error('Invalid credentials');

    const isValid = await bcrypt.compare(pass, user.password);
    if (!isValid) throw new Error('Invalid credentials');

    return this.generateTokens(user.id, user.role);
  }

  static async generateTokens(userId, role) {
    const accessToken = jwt.sign({ id: userId, role }, process.env.JWT_SECRET, { expiresIn: '15m' });
    const refreshToken = jwt.sign({ id: userId }, process.env.REFRESH_TOKEN_SECRET, { expiresIn: '7d' });

    await prisma.refreshToken.create({
      data: { token: refreshToken, userId, expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000) }
    });

    return { accessToken, refreshToken };
  }

  static async logout(token) {
    await prisma.refreshToken.deleteMany({ where: { token } });
  }
}

module.exports = AuthService;
