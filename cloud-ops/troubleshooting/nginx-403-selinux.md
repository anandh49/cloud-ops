## 1.Symptom
page forbidden 403

## 2. Root cause
despite checking nginx -t and checking permissions of files, page showed forbidden
reason: Selinux permission denied due to context was var_t

## 3.Resolution
Solved: changed to default httpd_sys_content_t [restorecon -Rv...... ]
