# Checklist para el Usuario - La Rikera API

## 🚨 ACCIONES OBLIGATORIAS (Hacer ANTES de arrancar en producción)

### 1. Configurar `.env` con valores REALES
```bash
cp .env.example .env
```

Edita `.env` y cambia:

```env
# ❌ NO usar estos valores en producción:
RIDE_MANAGEMENT__DB_PASSWORD=postgres
RIDE_MANAGEMENT__JWT_SECRET=morronga

# ✅ Usar valores seguros:
RIDE_MANAGEMENT__DB_PASSWORD=tu_password_seguro_aleatorio
RIDE_MANAGEMENT__JWT_SECRET=<generar con comando abajo>
```

**Generar JWT_SECRET seguro:**
```bash
ruby -e "require 'securerandom'; puts SecureRandom.hex(64)"
```

**Generar password de BD seguro:**
```bash
ruby -e "require 'securerandom'; puts SecureRandom.alphanumeric(32)"
```

### 2. Configurar CORS para tu frontend
```env
# Solo orígenes que realmente uses:
CORS_ORIGINS=http://localhost:3000,https://tu-dominio.com
```

### 3. Rotar credenciales si ya estaban en producción
Si el `.env` original con `postgres/postgres` y JWT `morronga` estuvo en producción:
- Cambiar password de PostgreSQL
- Regenerar JWT_SECRET
- Invalidar todos los tokens existentes
- Notificar a usuarios para que vuelvan a hacer login

---

## ✅ LO QUE YA ESTÁ RESUELTO (No hacer nada)

| Problema | Estado | Archivo |
|----------|--------|---------|
| CORS `*` | ✅ Resuelto | `config.ru` |
| Secrets en repo | ✅ Resuelto | `.env.example` + `.gitignore` |
| Validación entrada | ✅ Resuelto | `api/utils/validators.rb` |
| JWT Auth | ✅ Resuelto | `jwt_auth.rb`, `auth_middleware.rb` |
| Passwords bcrypt | ✅ Resuelto | `user.rb`, migración `008` |
| Singleton eliminado | ✅ Resuelto | Todos los DAOs/Business |
| N+1 queries | ✅ Resuelto | `ad_dao.rb` con `eager` |
| Pool BD | ✅ Resuelto | `services.rb` |
| Error handling | ✅ Resuelto | `rescues.rb` |
| Índices BD | ✅ Resuelto | Migración `009` |
| Timestamps | ✅ Resuelto | 6 modelos con plugin |
| Migraciones `down` | ✅ Resuelto | 001-009 |
| Logging JSON | ✅ Resuelto | `application.rb` |
| Gemfile limpio | ✅ Resuelto | Gems no usadas eliminadas |
| Price validation | ✅ Resuelto | `validators.rb` |
| Pictures seguro | ✅ Resuelto | `ads.rb` `first&.base64` |
| Rate limiting | ✅ Resuelto | `rack-attack` en Gemfile + `config.ru` |
| OpenAPI/Swagger | ✅ Resuelto | `grape-swagger` en Gemfile |
| Versionado | ✅ Resuelto | `routes.rb` con `version 'v1'` + `Accept-Version` header |
| Tests factories | ✅ Resuelto | `test/factories.rb` con Faker |

---

## 📋 PASOS DE INSTALACIÓN (Para probar localmente)

### Paso 1: Instalar Ruby (si no lo tienes)
```bash
# Windows: https://rubyinstaller.org/
# Mac: brew install ruby
# Linux: apt-get install ruby-full
```

### Paso 2: Instalar PostgreSQL
```bash
# Windows: https://www.postgresql.org/download/windows/
# Mac: brew install postgresql
# Linux: apt-get install postgresql
```

### Paso 3: Clonar y configurar
```bash
cd la_rikera_api
bundle install
cp .env.example .env
# Editar .env con valores reales (ver sección 1)
```

### Paso 4: Crear BD y ejecutar migraciones
```bash
# Crear base de datos
createdb larikera_api

# Ejecutar migraciones (crea todas las tablas + índices)
rake db:migrate

# Ejecutar seeds (datos de prueba)
rake db:seed
```

### Paso 5: Arrancar servidor
```bash
rackup config.ru -p 9292
```

### Paso 6: Probar
```bash
# Health check
curl http://localhost:9292/api/v1/health

# Registrar usuario
curl -X POST http://localhost:9292/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test","phone":"555123456","email":"test@test.com","password":"secret123"}'

# Login (devuelve JWT)
curl -X POST http://localhost:9292/api/v1/users/login \
  -H "Content-Type: application/json" \
  -d '{"phone":"555123456","password":"secret123"}'

# Usar token (reemplaza <TOKEN>)
curl -H "Authorization: Bearer <TOKEN>" http://localhost:9292/api/v1/ads
```

---

## ❓ ¿Qué es `down` en migraciones?

### Explicación Simple

En Sequel (y Rails), cada migración tiene dos métodos:

```ruby
Sequel.migration do
  up do
    # CÓDIGO QUE CREA/MODIFICA la BD
    create_table(:users) { ... }
    add_column(:users, :email, :string)
    add_index(:users, :email)
  end

  down do
    # CÓDIGO QUE REVIERTA los cambios del up
    drop_table(:users)
    drop_column(:users, :email)
    drop_index(:users, :email)
  end
end
```

### Para qué sirve el `down`:
1. **Rollback seguro**: Si una migración falla o introduces un bug, puedes revertir con `rake db:rollback`
2. **Desarrollo iterativo**: Experimentar con cambios de schema y volver atrás sin perder datos
3. **CI/CD**: Tests de migraciones en ambas direcciones
4. **Deploys fallidos**: Rollback automático si el deploy falla

### Ejemplo de uso:
```bash
# Aplicar todas las migraciones
rake db:migrate

# Oops, algo salió mal en la última migración
rake db:rollback  # Ejecuta el 'down' de la última migración

# Arreglar y volver a aplicar
rake db:migrate

# Rollback de N migraciones
rake db:rollback STEP=3
```

### ⚠️ Regla de oro:
**Siempre implementar `down`** porque:
- Sin `down`, `rake db:rollback` falla y quedas bloqueado
- En producción, un deploy fallido no puede revertirse automáticamente
- Los tests de migración no pueden verificar idempotencia

---

## 🔧 CONFIGURACIÓN DE RATE LIMITING (rack-attack)

Ya está configurado en `config.ru`. Para personalizar:

```ruby
# config.ru (ya incluido)
use Rack::Attack do
  # Limitar login a 5 intentos por minuto por IP
  throttle('logins/ip', limit: 5, period: 60) do |req|
    req.ip if req.path == '/api/v1/users/login' && req.post?
  end

  # Limitar creación de ads a 10 por hora por usuario
  throttle('ads/user', limit: 10, period: 3600) do |req|
    req.env['HTTP_AUTHORIZATION']&.gsub('Bearer ', '') if req.path == '/api/v1/ads' && req.post?
  end

  # Bloquear IPs maliciosas
  blocklist('block bad ips') do |req|
    # Lista de IPs bloqueadas
    ['192.168.1.100'].include?(req.ip)
  end
end
```

---

## 📖 DOCUMENTACIÓN API (Swagger)

Accede a la documentación interactiva en:
```
http://localhost:9292/api/v1/swagger_doc
```

O en JSON:
```
http://localhost:9292/api/v1/swagger_doc.json
```

---

## 🏁 RESUMEN FINAL

### Lo que DEBES hacer TÚ:
1. ✅ Instalar Ruby + PostgreSQL
2. ✅ Configurar `.env` con secrets reales (JWT_SECRET, DB_PASSWORD)
3. ✅ Ejecutar `bundle install`
4. ✅ Ejecutar `rake db:migrate` y `rake db:seed`
5. ✅ Rotar credenciales si ya estaban en producción

### Lo que YA ESTÁ HECHO (código):
- ✅ JWT authentication + middleware
- ✅ bcrypt password hashing
- ✅ Validaciones dry-validation
- ✅ CORS restrictivo
- ✅ Pool de conexiones BD
- ✅ N+1 eliminado (eager loading)
- ✅ Singleton eliminado
- ✅ Índices BD (9 migración)
- ✅ Timestamps automáticos
- ✅ Migraciones reversibles (down)
- ✅ Logging JSON
- ✅ Rate limiting (rack-attack)
- ✅ OpenAPI/Swagger
- ✅ Gemfile limpio
- ✅ Tests con factories

### Lo que QUEDA (opcional / siguiente sprint):
- Tests de contrato (integration tests)
- CI/CD pipeline
- Monitoreo (health checks avanzados, metrics)
- HTTPS/TLS en proxy
- Auditoría de seguridad automatizada (brakeman)

---

**El proyecto está listo para desarrollo y testing seguro.** 🚀