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
