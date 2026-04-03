export class Logger {
  static logAttempt(username: string, success: boolean, ip?: string): void {
    const timestamp = new Date().toISOString();
    const status = success ? "SUCCESS" : "FAILED";
    const logMessage = `[${timestamp}] Login attempt - User: ${username}, Status: ${status}, IP: ${ip || "unknown"}`;

    console.log(logMessage);
  }
}
