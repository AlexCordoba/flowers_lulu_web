package com.mycompany.flowers_lulu_web.model;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;

/**
 * Modelo que representa un producto del inventario de la floristeria.
 */
public class Producto {

    private int id;
    private String nombre;
    private String tipo;
    private String descripcion;
    private BigDecimal precioCosto;
    private BigDecimal precioVenta;
    private int stock;
    private int stockMinimo;
    private boolean activo;
    private LocalDateTime fechaRegistro;

    public Producto() {
        this.precioCosto = BigDecimal.ZERO;
        this.precioVenta = BigDecimal.ZERO;
    }

    // -------------------------------------------------------
    // Logica de negocio
    // -------------------------------------------------------

    /** Retorna el margen de utilidad en porcentaje. */
    public BigDecimal getMargenUtilidad() {
        if (precioCosto == null || precioCosto.compareTo(BigDecimal.ZERO) == 0) {
            return BigDecimal.ZERO;
        }
        return precioVenta.subtract(precioCosto)
                          .divide(precioCosto, 4, RoundingMode.HALF_UP)
                          .multiply(new BigDecimal("100"))
                          .setScale(2, RoundingMode.HALF_UP);
    }

    /** Indica si el stock esta por debajo del minimo configurado. */
    public boolean isBajoStock() {
        return stock <= stockMinimo;
    }

    // -------------------------------------------------------
    // Getters y Setters
    // -------------------------------------------------------

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    public BigDecimal getPrecioCosto() { return precioCosto; }
    public void setPrecioCosto(BigDecimal precioCosto) { this.precioCosto = precioCosto; }

    public BigDecimal getPrecioVenta() { return precioVenta; }
    public void setPrecioVenta(BigDecimal precioVenta) { this.precioVenta = precioVenta; }

    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }

    public int getStockMinimo() { return stockMinimo; }
    public void setStockMinimo(int stockMinimo) { this.stockMinimo = stockMinimo; }

    public boolean isActivo() { return activo; }
    public void setActivo(boolean activo) { this.activo = activo; }

    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(LocalDateTime fechaRegistro) { this.fechaRegistro = fechaRegistro; }

    @Override
    public String toString() {
        return "Producto{id=" + id + ", nombre='" + nombre + "', stock=" + stock + "}";
    }
}
