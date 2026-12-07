# Informe de Auditoría Técnica: La Rikera API (Ruby Grape)

## 📁 Estructura del Proyecto

El proyecto es una API REST construida con **Ruby Grape** (~1.5) conectada a **PostgreSQL** mediante **Sequel** (~5.41). El código está organizado en las siguientes capas:

1. **Capa de Routes** (`api/routes/v1/routes.rb`): Punto de entrada que monta 6 módulos de endpoints (categories, users, ads, states, towns, pictures)
2. **Capa de Business** (`api/business/`): Lógica de negocio con patrones Singleton
3. **Capa de DAO** (`api/dao/`): Acceso a datos con operaciones CRUD
4. **Capa de Models** (`api/models/`): Modelos Sequel con validaciones y relaciones
5. **Capa de Utils** (`api/utils/`): Configuración JWT, validadores y middleware
6. **Capa de Tasks/Services** (`api/tasks/`): Inyección de dependencias y configuración de BD

## ⚠️ Problemas Críticos Identificados

| # | Severidad | Archivo | Problema | Solución |
|---|-----------|---------|----------|----------|
| 1 | **CRÍTICA** | `.env` / Gemfile | **Credenciales duras en código**: El `.env.example` muestra `DB_PASSWORD=postgres` y `JWT_SECRET=morronga` (contraseña y JWT triviales). Aunque `.gitignore` los excluye, el ejemplo es un riesgo si alguien lo copia. | **Obligatorio**: Rotar credenciales inmediatamente. Generar nuevos valores con `ruby -e "require 'securerandom'; puts SecureRandom.hex(64)"` para JWT y `SecureRandom.alphanumeric(32)` para BD. Invalidar todos los tokens existentes. |
| 2 | **ALTA** | `api/utils/jwt_auth.rb` | **Algoritmo HS256 sin validación de clave**: El `secret_key` se carga del config y falla si no está configurado. El algoritmo HS256 es menos seguro que RS256 para APIs públicas. | **Recomendado**: Migrar a RS256 con par de claves pública/privada. Añadir validación explícita de `JWT_SECRET` en tiempo de arranque. |
| 3 | **ALTA** | `api/utils/validators.rb` | **Validaciones de email incompletas**: El regex `/\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i` no cubre todos los emails válidos modernos y sí rejects algunos válidos. | **Mejorar**: Usar `dry-validation` con tipos de validación incorporados o librería `email_validator`. Documentar que la validación es básica. |
| 4 | **MEDIA** | `api/business/users.rb` | **Password validation en update**: En `update()`, la validación opcional de password usa `code: password || 'temp'` - si password es `nil`, valida `'temp'` (4 chars) lo cual es engañoso. | **Corregir**: Hacer la validación condicional o usar valor nulo explícito. |
| 5 | **MEDIA** | `api/business/pictures.rb` | **Lógica bugada en add_picture**: `base64 = [:base64]` y `ad_id = [:ad_id]` convierten params en arrays, luego `DAO::AdDAO.instance.search(ad_id)` busca con array en lugar de valor. | **Crítico**: Corregir para usar `params[:base64]` y `params[:ad_id]` directamente. |
| 6 | **MEDIA** | `api/models/ad.rb` | **N+1 query problem no resuelto en Pictures**: Aunque AdDAO usa `eager`, el modelo Ad no tiene `eager` configurado por defecto. Las queries de `search_by_name` en ads pueden causar N+1. | **Verificar**: Añadir `eager` en consultas críticas o configurar assocations. |
| 7 | **BAJA** | `api/routes/v1/routes.rb` | **Health endpoint sin auth**: `get :health` es público sin restricciones. Esto es intencional pero debe confirmarse que no expone información sensible. | **Validar**: Confirmar que health check no devuelve datos de configuración. |
| 8 | **BAJA** | Múltiples archivos | **Falta `factory_bot` o factories definidas**: Los tests usan `Faker` pero no hay factories explícitas definidas, lo que hace tests frágiles. | **Añadir**: Definir factories para User, Ad, Category, etc. |

## 🔒 Problemas de Seguridad

| # | Severidad | Comentario |
|---|-----------|------------|
| S1 | **CRÍTICA** | **JWT_SECRET débil por defecto**: `morronga` es un secreto terrible. Si alguien accede al `.env` en producción, puede falsificar tokens. |
| S2 | **CRÍTICA** | **Passwords en 'code' column**: El modelo usa una columna `code` para password con bcrypt, pero la migración 008 mantiene `code` como nullable para "compatibilidad". Riesgo de que `code` quede sin hashear. |
| S3 | **ALTA** | **Rate limiting incompleto**: `rack-attack` está configurado pero los bloqueos (`blocklist`) tienen `false` siempre, no bloqueando IPs reales. |
| S4 | **MEDIA** | **CORS configurado pero restrictivo**: Permite `localhost:3000` y `localhost:8080` por defecto, pero en producción debe restringirse a dominios reales. |
| S5 | **BAJA** | **SQL injection potencial**: Uso de `Sequel.like` con interpolación de strings en `ad_dao.rb` - aunque Sequel parametriza automáticamente, vale verificar. |

## 🐛 Problemas de Código y Lógica

| # | Severidad | Archivo | Descripción |
|---|-----------|---------|-------------|
| P1 | **CRÍTICA** | `api/business/pictures.rb` | **Lógica rota**: `base64 = [:base64]` crea array, no extrae valor del params. El `search_by_ad` también tiene `raise "El ado no existe"` (typo: "ado" en vez de "anuncio"). |
| P2 | **ALTA** | `api/business/categories.rb` | **Error en desactive/active**: Mensajes confusos: `raise "El usuario no existe: #{category_id}"` al operar sobre categorías. |
| P3 | **ALTA** | `api/business/ads.rb` | **Ownership check incompleto en update**: Verifica `admin? || ad[:contact][:id] == current_user_id` pero `ad[:contact]` puede ser nil si el ad no tiene usuario asociado. |
| P4 | **MEDIA** | `api/dao/category_dao.rb` | **Búsqueda restrictiva**: `search(category_id)` filtra `active: true AND parent_id: 0`, lo que limita búsquedas a categorías raíz activas somente. |
| P5 | **MEDIA** | `api/utils/config.rb` | **Configuración acoplada**: `Config.load_config` itera sobre `ENV` buscando prefijo `RIDE_MANAGEMENT__`. Si hay variables de entorno conflictivas, pueden causarse errores. |
| P6 | **BAJA** | Múltiples | **Tipos BigDecimal en validators**: `PriceType` usa `format: /\A\d+(\.\d{1,2})?\z/` que acepta como máximo 2 decimales, pero la validación `AdCreate` usa `decimal` sin formato, permitiendo más de 2 decimales en algunos casos. |

## 📊 Funcionalidades Incompletas o Pendientes

| # | Descripción | Impacto |
|---|-------------|----------|
| F1 | **Tests de integración faltantes**: Los tests unitarios existen (`test_*.rb`) pero no hay tests de integración que corran contra una BD real con seeds. | Alta - No se puede validar el flujo completo |
| F2 | **Documentación OpenAPI/Swagger**: `grape-swagger` está en Gemfile pero no se ve configuración activa en `config.ru` ni rutas expuestas. | Media - Falta documentación automática |
| F3 | **Subida de imágenes sin validación de tamaño**: Los pictures aceptan base64 strings sin límite de tamaño, puede causar DoS. | Media - Riesgo de consumo de memoria |
| F4 | **Endpoints de búsqueda parcial**: `ads search_by_name` y `categories search_subcategory` funcionan pero no hay tests que validen edge cases (strings vacíos, nil, etc.). | Baja |
| F5 | **No hay sistema de refreshing tokens**: El JWT tiene expiry de 24h (`TOKEN_EXPIRY = 24 * 60 * 60`). No hay endpoint `refresh` para obtener nuevo token sin re-autenticación. | Baja - UX limitada |
| F6 | **Validación de existencia de categoría/town en ads**: El `Business::Ads.new` asume que `category_id`, `town_id` existen pero no hay validación FK explícita en el business layer (depende de la BD con `on_delete: restrict`). | Media - Integridad referencial riesgosa |

## 📋 Recomendaciones Prioritarias

1. **Inmediate**: Rotar `JWT_SECRET` y `DB_PASSWORD` - valores actuales son inseguros
2. **Corto plazo**: Corregir lógica en `pictures.rb` (arrays en vez de valores directos)
3. **Mediano plazo**: Migrar validaciones de email a librería especializada
4. **Largo plazo**: Implementar refresh tokens y migración a RS256

## 🎯 Conclusión

El proyecto tiene una base sólida con:
- ✅ Arquitectura limpia (routes → business → dao → models)
- ✅ Validaciones con dry-validation/dry-schema
- ✅ JWT authentication + bcrypt password hashing
- ✅ Rate limiting con rack-attack
- ✅ CORS configurado
- ✅ Migraciones reversibles con Sequel
- ✅ Índices de rendimiento

**Puntos críticos a corregir inmediatamente**:
1. Credenciales duras en configuración
2. Lógica rota en pictures.rb (arrays vs valores)
3. Mensajes de error confusos en categories business

El proyecto está funcional pero requiere atención a seguridad y corrección de bugs lógicos menores antes de considerar producción.