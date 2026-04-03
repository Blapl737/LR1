import express, { Request, Response, NextFunction } from "express";
import dotenv from "dotenv";
import authRoutes from "./routes/authRoutes";

dotenv.config();

const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

const escapeHtml = (text: string): string => {
  return text.replace(/[&<>"'`]/g, (match) => {
    const escape: { [key: string]: string } = {
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#x27;",
      "`": "&#x60;",
    };
    return escape[match];
  });
};

app.use((req: Request, res: Response, next: NextFunction) => {
  const originalJson = res.json;

  res.json = function (data: any) {
    const sanitizeData = (obj: any): any => {
      if (typeof obj === "string") {
        return escapeHtml(obj);
      }

      if (Array.isArray(obj)) {
        return obj.map((item) => sanitizeData(item));
      }

      if (obj !== null && typeof obj === "object") {
        const sanitizedObj: { [key: string]: any } = {};
        for (const key in obj) {
          if (obj.hasOwnProperty(key)) {
            sanitizedObj[key] = sanitizeData(obj[key]);
          }
        }
        return sanitizedObj;
      }

      return obj;
    };

    const sanitizedData = sanitizeData(data);

    return originalJson.call(this, sanitizedData);
  };

  next();
});

app.use("/api/auth", authRoutes);

app.get("/", (req: Request, res: Response) => {
  res.json({
    message: "Микросервис аутентификации",
    endpoints: {
      register: "POST /api/auth/register",
      login: "POST /api/auth/login",
      logout: "POST /api/auth/logout",
      profile: "GET /api/auth/profile",
      moderator: "GET /api/auth/moderator",
      admin: "GET /api/auth/admin",
      refresh: "POST /api/auth/refresh",
    },
  });
});

app.use((req: Request, res: Response) => {
  res.status(404).json({ error: "Маршрут не найден" });
});

export default app;
