import { Router, Request, Response } from "express";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import { v4 as uuidv4 } from "uuid";
import { UserModel } from "../models/User";
import { Logger } from "../utils/logger";
import { loginRateLimiter } from "../middleware/rateLimit";
import { authenticate, authorize } from "../middleware/auth";

const router = Router();

router.post("/register", async (req: Request, res: Response): Promise<void> => {
  try {
    const { username, password, role = "user" } = req.body;

    if (!["user", "moderator", "admin"].includes(role)) {
      res.status(400).json({ error: "Недопустимая роль" });
      return;
    }

    if (UserModel.findByUsername(username)) {
      res.status(400).json({ error: "Пользователь уже существует" });
      return;
    }

    const passwordHash = await bcrypt.hash(password, 10);

    const user = UserModel.create({
      username,
      passwordHash,
      role: role as "user" | "moderator" | "admin",
    });

    res.status(201).json({
      message: "Пользователь успешно зарегистрирован",
      userId: user.id,
    });
  } catch (error) {
    res.status(500).json({ error: "Ошибка при регистрации" });
  }
});

router.post(
  "/login",
  loginRateLimiter,
  async (req: Request, res: Response): Promise<void> => {
    try {
      const { username, password } = req.body;
      const ip = req.ip;

      const user = UserModel.findByUsername(username);

      if (!user) {
        Logger.logAttempt(username, false, ip);
        res.status(401).json({ error: "Неверные учетные данные" });
        return;
      }

      if (user.lockUntil && user.lockUntil > new Date()) {
        const remainingTime = Math.ceil(
          (user.lockUntil.getTime() - Date.now()) / 1000,
        );
        res.status(429).json({
          error: `Аккаунт заблокирован. Попробуйте через ${remainingTime} секунд`,
        });
        return;
      }

      const isValidPassword = await bcrypt.compare(password, user.passwordHash);

      if (!isValidPassword) {
        user.loginAttempts += 1;

        if (user.loginAttempts >= 3) {
          user.lockUntil = new Date(Date.now() + 60 * 1000);
          user.loginAttempts = 0;
        }

        UserModel.update(user);
        Logger.logAttempt(username, false, ip);

        res.status(401).json({ error: "Неверные учетные данные" });
        return;
      }

      user.loginAttempts = 0;
      user.lockUntil = null;
      user.lastLogin = new Date();

      const tokenId = uuidv4();

      user.activeTokens.push(tokenId);

      if (user.activeTokens.length > 1) {
        user.activeTokens = [tokenId];
      }

      UserModel.update(user);

      const token = jwt.sign(
        {
          userId: user.id,
          role: user.role,
          tokenId: tokenId,
        },
        process.env.JWT_SECRET!,
        { expiresIn: "15m" },
      );

      Logger.logAttempt(username, true, ip);

      res.json({
        message: "Вход выполнен успешно",
        token,
        user: {
          id: user.id,
          username: user.username,
          role: user.role,
        },
      });
    } catch (error) {
      res.status(500).json({ error: "Ошибка при входе" });
    }
  },
);

router.post(
  "/logout",
  authenticate,
  async (req: Request, res: Response): Promise<void> => {
    try {
      const user = UserModel.findById(req.user.userId);

      if (user) {
        user.activeTokens = user.activeTokens.filter(
          (token) => token !== req.user.tokenId,
        );
        UserModel.update(user);
      }

      res.json({ message: "Выход выполнен успешно" });
    } catch (error) {
      res.status(500).json({ error: "Ошибка при выходе" });
    }
  },
);

router.post(
  "/refresh",
  authenticate,
  async (req: Request, res: Response): Promise<void> => {
    try {
      const user = UserModel.findById(req.user.userId);

      if (!user) {
        res.status(401).json({ error: "Пользователь не найден" });
        return;
      }

      user.activeTokens = user.activeTokens.filter(
        (token) => token !== req.user.tokenId,
      );

      const newTokenId = uuidv4();
      user.activeTokens.push(newTokenId);

      UserModel.update(user);

      const newToken = jwt.sign(
        {
          userId: user.id,
          role: user.role,
          tokenId: newTokenId,
        },
        process.env.JWT_SECRET!,
        { expiresIn: "15m" },
      );

      res.json({
        message: "Токен обновлен",
        token: newToken,
      });
    } catch (error) {
      res.status(500).json({ error: "Ошибка при обновлении токена" });
    }
  },
);

router.get("/profile", authenticate, (req: Request, res: Response): void => {
  const safeOutput = {
    userId: req.user.userId,
    role: req.user.role,
    message: "Добро пожаловать в ваш профиль",
  };

  res.json(safeOutput);
});

router.get(
  "/moderator",
  authenticate,
  authorize("moderator", "admin"),
  (req: Request, res: Response): void => {
    res.json({ message: "Панель модератора" });
  },
);

router.get(
  "/admin",
  authenticate,
  authorize("admin"),
  (req: Request, res: Response): void => {
    res.json({
      message: "Панель администратора",
      users: UserModel.getAll().map((user) => ({
        id: user.id,
        username: user.username,
        role: user.role,
        lastLogin: user.lastLogin,
      })),
    });
  },
);

export default router;
