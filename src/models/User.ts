export interface IUser {
  id: number;
  username: string;
  passwordHash: string;
  role: "user" | "moderator" | "admin";
  lastLogin: Date | null;
  loginAttempts: number;
  lockUntil: Date | null;
  activeTokens: string[];
}

export class UserModel {
  private static users: IUser[] = [];
  private static idCounter = 1;

  static create(
    user: Omit<
      IUser,
      "id" | "lastLogin" | "loginAttempts" | "lockUntil" | "activeTokens"
    >,
  ): IUser {
    const newUser: IUser = {
      ...user,
      id: this.idCounter++,
      lastLogin: null,
      loginAttempts: 0,
      lockUntil: null,
      activeTokens: [],
    };
    this.users.push(newUser);
    return newUser;
  }

  static findByUsername(username: string): IUser | undefined {
    return this.users.find((user) => user.username === username);
  }

  static findById(id: number): IUser | undefined {
    return this.users.find((user) => user.id === id);
  }

  static update(user: IUser): void {
    const index = this.users.findIndex((u) => u.id === user.id);
    if (index !== -1) {
      this.users[index] = user;
    }
  }

  static getAll(): IUser[] {
    return this.users;
  }
}
