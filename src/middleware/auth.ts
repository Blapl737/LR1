import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";
import { UserModel } from "../models/User";

declare global {
  namespace Express {
    interface Request {
      user?: any;
    }
  }
}

export interface JwtPayload {
  userId: number;
  role: "user" | "moderator" | "admin";
  tokenId: string;
}

export const authenticate = (
  req: Request,
  res: Response,
  next: NextFunction,
): void => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      res.status(401).json({ error: "Токен не предоставлен" });
      return;
    }

    const token = authHeader.split(" ")[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET!) as JwtPayload;

    const user = UserModel.findById(decoded.userId);
    if (!user || !user.activeTokens.includes(decoded.tokenId)) {
      res
        .status(401)
        .json({ error: "Недействительный токен или параллельная сессия" });
      return;
    }

    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({ error: "Недействительный токен" });
  }
};

export const authorize = (...roles: string[]) => {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (!req.user) {
      res.status(401).json({ error: "Не авторизован" });
      return;
    }

    if (!roles.includes(req.user.role)) {
      res.status(403).json({ error: "Доступ запрещен" });
      return;
    }

    next();
  };
};
