export function validateCredentials(username, password) {
  if (!username || typeof username !== 'string' || !/^[a-zA-Z0-9_]{3,32}$/.test(username)) {
    throw new Error('Username must be 3-32 alphanumeric characters or underscores.');
  }
  if (!password || typeof password !== 'string' || password.length < 4) {
    throw new Error('Password must be at least 4 characters.');
  }
  return username.toLowerCase();
}
