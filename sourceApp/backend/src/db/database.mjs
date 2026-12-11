function booleanValue(value, fallback) {
  if (value === undefined || value === '') return fallback;
  if (!['true', 'false'].includes(value)) throw new Error('Cấu hình boolean phải là true hoặc false.');
  return value === 'true';
}

export async function connectDatabase(env = process.env) {
  const driver = env.MSSQL_DRIVER || 'tedious';
  if (!['tedious', 'msnodesqlv8'].includes(driver)) throw new Error('MSSQL_DRIVER không được hỗ trợ.');
  const sql = (await import(driver === 'msnodesqlv8' ? 'mssql/msnodesqlv8.js' : 'mssql')).default;
  const server = env.MSSQL_SERVER;
  const database = env.MSSQL_DATABASE;
  if (!server || !database) throw new Error('Điền MSSQL_SERVER và MSSQL_DATABASE.');
  const trusted = booleanValue(env.MSSQL_TRUSTED_CONNECTION, false);
  const encrypt = booleanValue(env.MSSQL_ENCRYPT, true);
  const trustServerCertificate = booleanValue(env.MSSQL_TRUST_SERVER_CERTIFICATE, false);
  const config = {
    server, database,
    connectionTimeout: 15000,
    requestTimeout: 30000,
    pool: { max: 8, min: 0, idleTimeoutMillis: 30000 },
    options: { encrypt, trustServerCertificate, useUTC: true, trustedConnection: trusted }
  };
  if (trusted) {
    if (driver !== 'msnodesqlv8') throw new Error('Windows Authentication cần MSSQL_DRIVER=msnodesqlv8.');
    const odbcDriver = env.MSSQL_ODBC_DRIVER || 'ODBC Driver 17 for SQL Server';
    // Các giá trị chỉ đến từ cấu hình máy chủ; chặn dấu phân cách connection string.
    if ([server, database, odbcDriver].some(value => /[;{}\r\n]/.test(value))) throw new Error('Cấu hình kết nối không hợp lệ.');
    config.connectionString = `Driver={${odbcDriver}};Server=${server};Database=${database};Trusted_Connection=Yes;Encrypt=${encrypt ? 'Yes' : 'No'};TrustServerCertificate=${trustServerCertificate ? 'Yes' : 'No'};`;
  } else {
    if (!env.MSSQL_USER || !env.MSSQL_PASSWORD) throw new Error('Điền SQL login hoặc dùng Windows Authentication.');
    config.user = env.MSSQL_USER;
    config.password = env.MSSQL_PASSWORD;
    if (driver === 'tedious' && server.includes('\\')) {
      const [host, instanceName, extra] = server.split('\\');
      if (!host || !instanceName || extra) throw new Error('Tên SQL Server instance không hợp lệ.');
      config.server = host;
      config.options.instanceName = instanceName;
    }
    if (env.MSSQL_PORT) {
      const port = Number(env.MSSQL_PORT);
      if (!Number.isInteger(port) || port < 1 || port > 65535 || config.options.instanceName) throw new Error('MSSQL_PORT không hợp lệ hoặc trùng cấu hình instance.');
      config.port = port;
    }
  }
  const pool = new sql.ConnectionPool(config);
  pool.on('error', () => { /* Lỗi request được trả qua API; không in thông tin kết nối. */ });
  try {
    await pool.connect();
    return { pool, sql };
  } catch (error) {
    await pool.close().catch(() => {});
    throw error;
  }
}
