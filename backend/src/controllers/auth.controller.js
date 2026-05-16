const AuthService = require('../services/auth.service');

const register = async (req, res, next) => {
  try {
    const tokens = await AuthService.register(req.body);
    res.status(201).json({ success: true, data: tokens });
  } catch (error) { next(error); }
};

const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;
    const tokens = await AuthService.login(email, password);
    res.status(200).json({ success: true, data: tokens });
  } catch (error) { next(error); }
};

const logout = async (req, res, next) => {
  try {
    const { token } = req.body;
    await AuthService.logout(token);
    res.status(200).json({ success: true, message: 'Logged out' });
  } catch (error) { next(error); }
};

module.exports = { register, login, logout };
