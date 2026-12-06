# SEC-07 · 历史上传 URL 回填

`/uploads/*` 已要求 `exp` + `sig`（SEC-04）。旧数据里保存的是无签名路径，
在关闭 `UPLOAD_LEGACY_PUBLIC` 前需要回填。

## 1. 导出待签名路径

```sql
SELECT avt FROM users WHERE avt LIKE '/uploads/%'
UNION ALL SELECT avt FROM pets WHERE avt LIKE '/uploads/%'
UNION ALL SELECT jsonb_array_elements_text(photos) FROM pets
           WHERE photos ?| array[]::text[] AND photos::text LIKE '%/uploads/%'
UNION ALL SELECT avt FROM lost_pets WHERE avt LIKE '/uploads/%'
UNION ALL SELECT jsonb_array_elements_text(photos) FROM lost_pets
           WHERE photos::text LIKE '%/uploads/%'
UNION ALL SELECT path FROM pics WHERE path LIKE '/uploads/%';
```

保存为 `paths.txt`（绝对 URL 也支持，命令会保留 scheme/host）。

## 2. 生成签名 URL

```bash
cd ft-backend-go
UPLOAD_URL_SECRET=... go run ./cmd/resign-uploads < paths.txt > signed.txt
# 需要短期链接时：-ttl 24h；默认 exp=0（稳定 capability URL）
```

`signed.txt` 与 `paths.txt` 行序一一对应。

## 3. 回填数据库

把 (old,new) 对导入临时表后更新各列；JSONB 数组要用 `jsonb_set`/`replace`
保持数组形状。建议在事务中先 `EXPLAIN`/`SELECT` 核对命中行数，再执行更新。

## 4. 关闭兼容开关

确认所有新链接可用后，将 `UPLOAD_LEGACY_PUBLIC=false` 并重启后端。
未回填的历史链接会返回 403，这是 SEC-04 的预期行为。

## 5. 验收

- 随机抽 10 个旧文件，签名 URL 返回 200；
- 去掉 `sig` 返回 403；
- 数据库内不再存在无签名 `/uploads/` 路径：
  ```sql
  SELECT count(*) FROM users WHERE avt LIKE '/uploads/%' AND avt NOT LIKE '%sig=%';
  ```
