using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace FinanCoreMVC.Models
{
    public class Cuenta
    {
        public int IdCuenta { get; set; }

        [Required(ErrorMessage = "El número de cuenta es obligatorio.")]
        [StringLength(20, ErrorMessage = "El número de cuenta no debe superar los 20 caracteres.")]
        [Display(Name = "Número de Cuenta")]
        public string NumeroCuenta { get; set; }

        [Required(ErrorMessage = "Debe seleccionar un cliente titular.")]
        [Display(Name = "Cliente Titular")]
        public int IdCliente { get; set; }

        [Required(ErrorMessage = "Seleccione el tipo de cuenta.")]
        [Display(Name = "Tipo de Cuenta")]
        public string TipoCuenta { get; set; }

        [Required(ErrorMessage = "Seleccione la moneda.")]
        [StringLength(3)]
        [Display(Name = "Moneda")]
        public string Moneda { get; set; }

        [Required(ErrorMessage = "El saldo inicial es obligatorio.")]
        [Range(0.00, 999999999.99, ErrorMessage = "El saldo no puede ser negativo.")]
        [Display(Name = "Saldo Actual")]
        public decimal SaldoActual { get; set; }

        [Display(Name = "Fecha de Apertura")]
        public DateTime FechaApertura { get; set; }

        [Display(Name = "Estado")]
        public string Estado { get; set; }

        // Propiedad auxiliar (no existe como columna en tb_cuentas, sirve para mostrar el nombre del titular en las vistas)
        [Display(Name = "Titular")]
        public string NombreCliente { get; set; }

    }
}