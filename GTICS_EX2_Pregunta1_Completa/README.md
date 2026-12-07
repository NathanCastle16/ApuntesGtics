# GTICS — Examen 2 (2026-1): Pregunta 1

**Guía completa de la práctica realizada, paso a paso.**

Base: examen del 13 de julio de 2026, pregunta 1 (2.5 puntos), páginas 2 y 3 del PDF `EX2_2026-1.pdf` (páginas impresas 1 y 2). La práctica conserva las exigencias del enunciado, pero usa el proyecto de clase `clase9ws20232` y Northwind en lugar de `gameshop4`. No disponemos del esquema original de `gameshop4`.

## 0. Qué pidió la profesora y cómo lo adaptamos

| Exigencia del examen | Implementación de la práctica |
|---|---|
| Tabla `juegos` de `gameshop4` | Entidad `Product` de `northwind` |
| Todas las rutas empiezan con `/api/orders` | `@RequestMapping("/api/orders")` |
| Listar juegos y obtener un juego sin mostrar IDs | GET de productos con `@JsonProperty(WRITE_ONLY)` en Product, Category y Supplier |
| Mostrar información de género, plataforma, editora y distribuidora | Mostrar objetos completos `supplier` y `category`, las relaciones de nuestro ejemplo |
| POST y PUT con `application/json` | `consumes = MediaType.APPLICATION_JSON_VALUE`, `@RequestBody` |
| Creación y actualización totales, no parciales | `camposCompletos()` y `save()` |
| Sin ID al obtener o con campos faltantes al crear/actualizar: HTTP 400 | `ResponseEntity.badRequest().body(respuesta)` |
| Respuestas personalizadas | `HashMap` con `result`, `data`, `new_id`, `updated_id` o `msg` |
| Entregar documentación y capturas de código y pruebas | Sección de documentación y evidencias de esta guía |

La indicación general del examen pidió PDF en Paideia; la sección de la pregunta menciona Word o PDF. Para evitar discrepancias, preparar PDF. Sin código no se asignaba puntaje a la pregunta. No se pidió DELETE ni Spring Security en esta pregunta; conservamos la seguridad que habíamos instalado antes.

Respuestas requeridas (representadas como JSON válido, ejemplos):

```json
{"result":"success","data":[]}
```
```json
{"result":"success","data":{"new_id":12}}
```
```json
{"result":"success","data":{"updated_id":12}}
```
```json
{"result":"error","msg":"parámetros incorrectos"}
```

## 1. Preparar el entorno (prerrequisitos ya realizados)

1. Abrir en IntelliJ el proyecto Maven de la clase 9.2 que contiene `pom.xml`.
2. En Project Structure → Project y Modules → Dependencies, usar Java 17 (Corretto 17 en nuestro equipo). Habilitar annotation processing para Lombok si aparece el aviso. Con Java 17 se resolvió `ExceptionInInitializerError / TypeTag :: UNKNOWN` en nuestra práctica previa.
3. Importar Maven. El proyecto usa Spring Boot 3.1.4, Spring Web, Spring Data JPA, MySQL Connector y Lombok.
4. En MySQL Workbench, abrir y ejecutar `database/northwind_practica.sql` (incluido en el ZIP). Crea las tres tablas y los datos iniciales de práctica sin borrar las bases existentes.
5. Verificar:

```sql
USE northwind;
SHOW TABLES;
SELECT * FROM products;
```

6. Configurar `src/main/resources/application.properties`. El siguiente ejemplo evita publicar contraseñas. Definir las variables `DB_PASSWORD` y `API_PASSWORD` en el entorno de ejecución (IntelliJ → Run Configuration → Environment variables); opcionalmente definir `DB_USER` y `API_USER`. En tu equipo también puedes conservar tu configuración local sin subirla a GitHub.

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/northwind
spring.datasource.username=${DB_USER:root}
spring.datasource.password=${DB_PASSWORD}
server.port=8080
spring.jpa.hibernate.naming.physical-strategy=org.hibernate.boot.model.naming.PhysicalNamingStrategyStandardImpl
spring.security.user.name=${API_USER:usuario}
spring.security.user.password=${API_PASSWORD}
```

7. Arrancar `Clase9ws20232Application` y comprobar que Tomcat inicia en 8080 y HikariPool se conecta a MySQL. Mantener la aplicación ejecutándose para las pruebas.

**Puerto 3306:** MySQL. **Puerto 8080:** API Spring Boot.

### Estructura de archivos

```text
src/main/java/com/example/clase9ws20232/
├── controller/
│   ├── ProductoController.java  (original: conservar)
│   ├── CategoryController.java  (original: conservar)
│   ├── SupplierController.java  (original: conservar)
│   └── OrderController.java     (nuevo)
├── entity/
│   ├── Product.java            (agregar anotación al id)
│   ├── Category.java           (agregar anotación al id)
│   └── Supplier.java           (agregar anotación al id)
├── repository/
│   └── ProductRepository.java  (reutilizar original)
├── security/
│   └── WebSecurityConfig.java   (agregar ruta)
└── Clase9ws20232Application.java
```

## 2. Los once pasos que seguimos

### Paso 1. Crear el controlador

Clic derecho en `controller` → New → Java Class → `OrderController`. No borrar `ProductoController`.

### Paso 2. Programar GET para listar

Usar `@RestController`, `@RequestMapping("/api/orders")` y el constructor para inyectar `ProductRepository`. El método `listar()` del código completo (sección 3) devuelve `result: success` y `data` con `findAll()`. Antes devolvíamos directamente un arreglo de productos; ahora la lista está dentro de `data`.

### Paso 3. Habilitar la ruta en Spring Security

En `WebSecurityConfig` colocar `.requestMatchers("/api/orders", "/api/orders/**").authenticated()` antes de `.anyRequest().denyAll()`. Ver la configuración completa en la sección 6. Sin este cambio, la nueva ruta quedaría bloqueada.

### Paso 4. Probar el listado

Reiniciar la aplicación, usar GET `http://localhost:8080/api/orders` en Postman, Basic Auth con las credenciales locales y Body → none. La primera captura confirmó 200 y los campos `result` y `data`. Todavía se mostraban IDs.

### Paso 5. Ocultar los IDs

Agregar el import `JsonProperty` y `@JsonProperty(access = JsonProperty.Access.WRITE_ONLY)` al campo `id` de las tres entidades. Mantener sus demás anotaciones originales. Reiniciar y volver a enviar el GET. Los IDs desaparecen del JSON, pero se mantienen en MySQL y se pueden recibir en POST/PUT. Ver sección 4.

### Paso 6. Obtener por ID

Agregar el método `obtener()` de la sección 3. Usamos `@GetMapping("/obtener")` con `@RequestParam(value = "id", required = false) String idStr`. Esto deja que el propio método controle el ID ausente, en lugar de que Spring responda antes de entrar. Convertir con `Integer.parseInt()`, buscar con `findById()`, comprobar `isPresent()` y armar el `HashMap`.

Probar GET `/api/orders/obtener?id=2` (200, Chang) y `/api/orders/obtener` (400). Ambas pruebas quedaron confirmadas en capturas.

### Paso 7. Programar POST y validar campos

Agregar `camposCompletos(Product p)` y `crear()` de la sección 3. Con `&&` todas las condiciones deben cumplirse, y los controles de null preceden a los accesos a objetos relacionados. `setId(null)` evita reutilizar un identificador recibido en una creación. `save()` devuelve la entidad guardada, cuyo ID se coloca en `data.new_id`. Se responde 201.

### Paso 8. Probar POST

En Postman: POST, misma ruta base, Basic Auth, Body → raw → JSON. Enviar primero un producto completo; luego uno incompleto. Resultados esperados: 201 y 400 respectivamente. El usuario confirmó que ambas pruebas salieron correctamente. Los JSON exactos de prueba están en la sección 7.

### Paso 9. Programar PUT completo

Agregar `actualizar()` de la sección 3. Reutilizar `camposCompletos()` y validar que haya ID y que `existsById()` sea verdadero. `save()` actualiza la entidad completa. La respuesta exitosa contiene `data.updated_id` y código 200. No es el PUT parcial con formulario que usamos en la práctica inicial.

### Paso 10. Probar PUT

Enviar todos los campos y el ID generado en POST. Luego enviar únicamente ID y precio para comprobar el rechazo con 400. El usuario confirmó que salió correctamente. Los JSON están en la sección 7.

### Paso 11. Documentar

Por cada servicio indicar URL, método, entradas y salidas, tipos, código de estado y evidencias del código y de Postman. Ver sección 7 y el apartado de entrega. No omitir el código.

## 3. Controlador completo: `controller/OrderController.java`

```java
package com.example.clase9ws20232.controller;

import com.example.clase9ws20232.entity.Product;
import com.example.clase9ws20232.repository.ProductRepository;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import java.util.HashMap;
import java.util.List;
import java.util.Optional;

@RestController
@RequestMapping("/api/orders")
public class OrderController {
    final ProductRepository productRepository;

    public OrderController(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    // LISTAR
    @GetMapping("")
    public HashMap<String, Object> listar() {
        HashMap<String, Object> respuesta = new HashMap<>();
        List<Product> productos = productRepository.findAll();
        respuesta.put("result", "success");
        respuesta.put("data", productos);
        return respuesta;
    }

    // OBTENER
    @GetMapping("/obtener")
    public ResponseEntity<HashMap<String, Object>> obtener(
            @RequestParam(value = "id", required = false) String idStr) {
        HashMap<String, Object> respuesta = new HashMap<>();
        try {
            int id = Integer.parseInt(idStr);
            Optional<Product> producto = productRepository.findById(id);
            if (producto.isPresent()) {
                respuesta.put("result", "success");
                respuesta.put("data", producto.get());
                return ResponseEntity.ok(respuesta);
            }
        } catch (NumberFormatException e) {
            // ID incorrecto o ausente
        }
        respuesta.put("result", "error");
        respuesta.put("msg", "parámetros incorrectos");
        return ResponseEntity.badRequest().body(respuesta);
    }

    // VALIDAR CAMPOS
    private boolean camposCompletos(Product p) {
        return p != null
            && p.getProductName() != null
            && p.getUnitPrice() != null
            && p.getUnitsInStock() != null
            && p.getUnitsOnOrder() != null
            && p.getQuantityPerUnit() != null
            && p.getReorderLevel() != null
            && p.getDiscontinued() != null
            && p.getSupplier() != null
            && p.getSupplier().getId() != null
            && p.getCategory() != null
            && p.getCategory().getId() != null;
    }

    // CREAR
    @PostMapping(value = "", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<HashMap<String, Object>> crear(
            @RequestBody(required = false) Product product) {
        HashMap<String, Object> respuesta = new HashMap<>();
        if (!camposCompletos(product)) {
            respuesta.put("result", "error");
            respuesta.put("msg", "parámetros incorrectos");
            return ResponseEntity.badRequest().body(respuesta);
        }
        product.setId(null);
        Product nuevo = productRepository.save(product);
        HashMap<String, Object> data = new HashMap<>();
        data.put("new_id", nuevo.getId());
        respuesta.put("result", "success");
        respuesta.put("data", data);
        return ResponseEntity.status(HttpStatus.CREATED).body(respuesta);
    }

    // ACTUALIZAR
    @PutMapping(value = "", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<HashMap<String, Object>> actualizar(
            @RequestBody(required = false) Product product) {
        HashMap<String, Object> respuesta = new HashMap<>();
        if (!camposCompletos(product)
                || product.getId() == null
                || !productRepository.existsById(product.getId())) {
            respuesta.put("result", "error");
            respuesta.put("msg", "parámetros incorrectos");
            return ResponseEntity.badRequest().body(respuesta);
        }
        productRepository.save(product);
        HashMap<String, Object> data = new HashMap<>();
        data.put("updated_id", product.getId());
        respuesta.put("result", "success");
        respuesta.put("data", data);
        return ResponseEntity.ok(respuesta);
    }
}
```

## 4. Entidades: ocultar IDs

En `Product.java`, `Supplier.java` y `Category.java`, agregar el import:

```java
import com.fasterxml.jackson.annotation.JsonProperty;
```

Agregar sobre el atributo `id`, conservando sus anotaciones existentes:

```java
@JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
```

Ejemplo en `Product.java` (repetir sobre el ID de las otras dos entidades, manteniendo los nombres de columna originales):

```java
@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
@Column(name = "ProductID", nullable = false)
@JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
private Integer id;
```

Permite recibir el ID en JSON, pero no mostrarlo al serializar la entidad. Afecta también al controlador `/product`. No borra IDs de la base de datos ni impide devolver `new_id` o `updated_id` en un HashMap.

## 5. Repositorio

Se reutiliza `ProductRepository` del proyecto base. Si se crea otro equivalente, su estructura mínima es:

```java
package com.example.clase9ws20232.repository;

import com.example.clase9ws20232.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Integer> {
}
```

Conservar las consultas adicionales que existan en el repositorio original.

## 6. Seguridad

Dependencia dentro de `<dependencies>` de `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

`security/WebSecurityConfig.java`:

```java
package com.example.clase9ws20232.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class WebSecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http.sessionManagement().sessionCreationPolicy(SessionCreationPolicy.STATELESS);
        http.csrf().disable();
        http.httpBasic();
        http.authorizeHttpRequests()
            .requestMatchers("/product/prueba").permitAll()
            .requestMatchers("/product", "/product/**").authenticated()
            .requestMatchers("/api/orders", "/api/orders/**").authenticated()
            .anyRequest().denyAll();
        return http.build();
    }
}
```

Configuración para práctica local, con la sintaxis de Spring Boot 3.1.4. En producción usar HTTPS y evaluar la protección CSRF. Spring Security fue un extra de nuestra práctica, no una exigencia expresa de la pregunta 1 anterior.

## 7. Documentación y pruebas Postman

Base: `http://localhost:8080`. Authorization: Basic Auth con credenciales locales. GET sin Body; POST y PUT con Body > raw > JSON (`Content-Type: application/json`).

| Método | Ruta | Entrada | Estado esperado |
|---|---|---|---|
| GET | `/api/orders` | Ninguna | 200 |
| GET | `/api/orders/obtener?id=2` | id entero | 200 |
| GET | `/api/orders/obtener` | ID ausente | 400 |
| POST | `/api/orders` | Producto completo sin ID | 201 |
| POST | `/api/orders` | Producto incompleto | 400 |
| PUT | `/api/orders` | Producto completo con ID existente | 200 |
| PUT | `/api/orders` | Producto incompleto | 400 |

### POST: crear

```json
{
  "productName": "Jugo de naranja",
  "unitPrice": 15,
  "unitsInStock": 50,
  "unitsOnOrder": 0,
  "quantityPerUnit": "1 botella",
  "reorderLevel": 5,
  "discontinued": false,
  "supplier": {"id": 1},
  "category": {"id": 1}
}
```

Respuesta 201: `{"result":"success","data":{"new_id":12}}`. ID 12 ilustrativo: usar el generado realmente.

### PUT: actualizar

```json
{
  "id": 12,
  "productName": "Jugo de naranja",
  "unitPrice": 20,
  "unitsInStock": 80,
  "unitsOnOrder": 0,
  "quantityPerUnit": "1 botella",
  "reorderLevel": 5,
  "discontinued": false,
  "supplier": {"id": 1},
  "category": {"id": 1}
}
```

Respuesta 200: `{"result":"success","data":{"updated_id":12}}`.

### POST incompleto (segunda prueba)

```json
{"productName":"Jugo de manzana","unitPrice":10}
```

Debe devolver 400 y no crear ningún registro.

### PUT incompleto (segunda prueba)

```json
{"id":12,"unitPrice":25}
```

Debe devolver 400 y mantener el precio en 20 y el stock en 80 si el PUT completo anterior se realizó con los datos indicados. El ID 12 es de ejemplo; reemplazarlo por el real.

### GET: listar y obtener

Ejemplos abreviados (las entidades devuelven más campos):

```json
{"result":"success","data":[{"productName":"Chai","unitPrice":18}]}
```

```json
{"result":"success","data":{"productName":"Chang","unitPrice":19}}
```

### Error 400

```json
{"result":"error","msg":"parámetros incorrectos"}
```

| Campo de entrada POST/PUT | Tipo | Observación |
|---|---|---|
| id | Entero | Requerido en PUT; POST lo ignora |
| productName | Cadena | Obligatorio |
| unitPrice | Decimal | Obligatorio |
| unitsInStock | Entero | Obligatorio |
| unitsOnOrder | Entero | Obligatorio |
| quantityPerUnit | Cadena | Obligatorio |
| reorderLevel | Entero | Obligatorio |
| discontinued | Booleano | Obligatorio |
| supplier | Objeto JSON | Obligatorio, con id entero |
| category | Objeto JSON | Obligatorio, con id entero |

### Argumentos de salida

| Campo | Tipo | Descripción |
|---|---|---|
| result | String | `success` o `error` |
| data (listar) | Array JSON | Lista de productos sin IDs |
| data (obtener) | Objeto JSON | Producto sin IDs |
| data.new_id | Entero | ID generado por POST |
| data.updated_id | Entero | ID actualizado por PUT |
| msg | String | Mensaje de error |

Campos de los productos devueltos: `productName`, `unitPrice`, `unitsInStock`, `unitsOnOrder`, `quantityPerUnit`, `reorderLevel`, `discontinued`, `supplier` y `category`. Los objetos relacionados contienen los datos correspondientes (no sus IDs). Los ejemplos JSON anteriores son abreviados; para la entrega copiar el JSON completo de la API real.

### Evidencias para la entrega

Por cada servicio incluir URL, método, argumentos de entrada y salida (tipos y respuestas completas según la API real), capturas del código de IntelliJ y resultados correctos e incorrectos en Postman. No mostrar credenciales. El README es una guía de estudio; no sustituye el PDF solicitado en el examen anterior.

## 8. Evidencias reales y recordatorio para el examen

Las siguientes capturas corresponden a la práctica de la pregunta 1. Se ocultaron el área de cuenta y credenciales antes de preparar el paquete público.

**GET inicial: 200 OK, con IDs**

![Listado inicial](evidencias/01-listar-antes-ocultar-ids.png)

**GET final: 200 OK, sin IDs**

![Listado sin IDs](evidencias/02-listar-sin-ids.png)

**GET sin ID: 400 Bad Request**

![ID ausente](evidencias/03-obtener-sin-id-400.png)

**GET con ID 2: 200 OK, Chang**

![Producto encontrado](evidencias/04-obtener-id2-200.png)

POST completo/incompleto y PUT completo/incompleto: confirmados verbalmente por el usuario. No se recibieron capturas de estas cuatro pruebas de `/api/orders`. No confundirlas con las capturas de la práctica anterior de `/product`. Tampoco se recibieron capturas de IntelliJ con los métodos del nuevo controlador; los archivos Java incluidos son código recopilado, no screenshots.

### Qué copiar a tu entrega en Paideia

| Servicio | Código que debes capturar | Prueba en Postman |
|---|---|---|
| Listar | `listar()` y anotaciones para ocultar ID | GET listado final |
| Obtener | `obtener()` | GET con ID / sin ID |
| Crear | `crear()` y `camposCompletos()` | POST completo / incompleto |
| Actualizar | `actualizar()` y `camposCompletos()` | PUT completo / incompleto |

Para cada uno: nombre, URL, método, argumentos de entrada y salida con tipos, ejemplos JSON reales, estados HTTP y las capturas. Utilizar PDF si las instrucciones de entrega son las mismas que el ciclo anterior. No publicar claves ni el examen escaneado de otro alumno.

### Funciones y casos prácticos (repaso)

| Código | Para qué sirve | Ejemplo |
|---|---|---|
| `@RestController` | Exponer métodos que devuelven datos HTTP | API de catálogo |
| `@RequestMapping` | Establecer la ruta base | `/api/orders` |
| `@GetMapping`, `@PostMapping`, `@PutMapping` | Asociar solicitudes HTTP a métodos | Consultar, registrar, actualizar |
| `HashMap` / `put()` | Construir respuestas llave-valor | `result: success` |
| `findAll()` | Consultar todos los registros | Mostrar catálogo |
| `@RequestParam` | Obtener parámetros de solicitud | `?id=2` |
| `Integer.parseInt()` | Convertir texto a entero | Convertir `"2"` a 2 |
| `Optional` / `isPresent()` / `get()` | Manejar un registro que puede no existir | Obtener Chang si se encontró |
| `@RequestBody` | Deserializar JSON a un objeto Java | Recibir un producto completo |
| `consumes` | Indicar el formato de solicitud aceptado | `application/json` |
| `!= null`, `&&` y `||` | Comprobar presencia y combinar condiciones | Rechazar campos faltantes |
| `existsById()` | Verificar existencia de un ID | No actualizar un producto inexistente |
| `save()` | Persistir una entidad nueva o existente | Registrar o modificar un jugo |
| `ResponseEntity` | Controlar cuerpo y código HTTP | Responder 201 o 400 |
| `WRITE_ONLY` | Recibir un atributo sin exponerlo en JSON de salida | Ocultar IDs |
| `authenticated()` | Exigir autenticación | Proteger la ruta de práctica |

Regla para URL: servidor + `@RequestMapping` + ruta del método + parámetros `?clave=valor` cuando corresponda. En una solicitud real no se escriben las llaves de una `@PathVariable`.

## 9. Adaptación a otra base de datos y limitaciones

Cambiar entidad, repositorio y validaciones según las tablas que entregue la profesora; conservar las rutas y formatos exactos que indique el enunciado nuevo. Esta práctica verifica presencia de campos, no todas las reglas de negocio. No incluye manejo personalizado de JSON mal formado ni validación previa de la existencia de las referencias a proveedor y categoría. No se ha compilado de nuevo este README; recoge los fragmentos de la práctica que el estudiante confirmó haber probado. Los ejemplos JSON son abreviados y no reemplazan los datos reales de Postman.

## 10. Contenido del paquete y alcance

- `README.md`: toda la guía y el código de la pregunta 1.
- `codigo/`: OrderController y WebSecurityConfig completos, repositorio mínimo de referencia y configuración sin secretos. Copiar los cambios al proyecto base; no es un proyecto Maven autónomo.
- `database/`: script original de práctica Northwind que utilizamos.
- `evidencias/`: cuatro capturas auténticas con datos de acceso ocultos.
- `.gitignore`: evita subir archivos locales sensibles.

No se incluyen los archivos completos originales de las entidades, el `pom.xml` original ni otros controladores porque no se recibió el proyecto Java completo. En el README están las modificaciones exactas que realizamos y el fragmento de dependencia Maven. No se incluye el examen escaneado por privacidad. El código recopilado no fue recompilado aquí.

La pregunta 1 está practicada; las preguntas 2 a 5 se identificaron en el análisis anterior, pero todavía no se han desarrollado paso a paso.
