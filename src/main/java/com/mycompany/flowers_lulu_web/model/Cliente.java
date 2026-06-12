package com.mycompany.flowers_lulu_web.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.MonthDay;

/**
 * Modelo que representa un cliente de la floristeria.
 */
public class Cliente {

    private int id;
    private String nombre;
    private String email;
    private String telefono;
    private String direccion;
    private LocalDate fechaCumpleanos;
    private LocalDateTime fechaRegistro;

    public Cliente() {}

    /** Indica si el cumpleanos del cliente es hoy o en los proximos 7 dias. */
    public boolean isCumpleanosProximo() {
        if (fechaCumpleanos == null) return false;
        MonthDay hoy    = MonthDay.now();
        MonthDay cumple = MonthDay.from(fechaCumpleanos);
        for (int i = 0; i <= 7; i++) {
            if (hoy.equals(cumple)) return true;
            hoy = MonthDay.from(LocalDate.now().plusDays(i));
        }
        return false;
    }

    // -------------------------------------------------------
    // Getters y Setters
    // -------------------------------------------------------

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getTelefono() { return telefono; }
    public void setTelefono(String telefono) { this.telefono = telefono; }

    public String getDireccion() { return direccion; }
    public void setDireccion(String direccion) { this.direccion = direccion; }

    public LocalDate getFechaCumpleanos() { return fechaCumpleanos; }
    public void setFechaCumpleanos(LocalDate fechaCumpleanos) { this.fechaCumpleanos = fechaCumpleanos; }

    public LocalDateTime getFechaRegistro() { return fechaRegistro; }
    public void setFechaRegistro(LocalDateTime fechaRegistro) { this.fechaRegistro = fechaRegistro; }

    @Override
    public String toString() {
        return "Cliente{id=" + id + ", nombre='" + nombre + "'}";
    }
}
