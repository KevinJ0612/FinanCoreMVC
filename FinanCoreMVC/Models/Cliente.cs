using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace FinanCoreMVC.Models
{
    public class Cliente
    {
        public int IdCliente { get; set; }

        [Required(ErrorMessage = "El DNI es obligatorio.")]
        [RegularExpression(@"^\d{8}$", ErrorMessage = "El DNI debe tener exactamente 8 dígitos numéricos.")]
        [Display(Name = "DNI")]
        public string Dni { get; set; }

        [Required(ErrorMessage = "Los nombres son obligatorios.")]
        [StringLength(80)]
        [Display(Name = "Nombres")]
        public string Nombres { get; set; }

        [Required(ErrorMessage = "Los apellidos son obligatorios.")]
        [StringLength(80)]
        [Display(Name = "Apellidos")]
        public string Apellidos { get; set; }

        [Required(ErrorMessage = "El correo electrónico es obligatorio.")]
        [EmailAddress(ErrorMessage = "Ingrese un formato de correo válido.")]
        [StringLength(100)]
        [Display(Name = "Correo Electrónico")]
        public string Email { get; set; }

        [StringLength(15)]
        [Display(Name = "Teléfono")]
        public string Telefono { get; set; }

        [Range(0, 1000, ErrorMessage = "El score crediticio debe estar entre 0 y 1000.")]
        [Display(Name = "Score Crediticio")]
        public int ScoreCrediticio { get; set; }

        [Display(Name = "Fecha de Registro")]
        public DateTime FechaRegistro { get; set; }

        [Display(Name = "Estado")]
        public bool Estado { get; set; }

        // Propiedad auxiliar de solo lectura para mostrar el nombre unido en listas desplegables
        public string NombreCompleto
        {
            get { return $"{Nombres} {Apellidos}"; }
        }
    }
}