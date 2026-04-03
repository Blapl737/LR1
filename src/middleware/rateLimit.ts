import rateLimit from "express-rate-limit";

export const loginRateLimiter = rateLimit({
  windowMs: 60 * 1000,
  max: 3,
  message: {
    error: "Слишком много попыток входа. Пожалуйста, подождите 1 минуту.",
  },
  standardHeaders: true,
  legacyHeaders: false,
});
