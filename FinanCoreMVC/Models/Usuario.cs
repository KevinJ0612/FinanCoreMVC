
using System.ComponentModel.DataAnnotations;


namespace FinanCoreMVC.Models
{
    public class Usuario
    { 
            public int IdUsuario { get; set; }

        [Required(ErrorMessage = "El nombre de usuario es obligatorio.")]
        [StringLength(50, ErrorMessage = "El nombre de usuario no debe superar los 50 caracteres.")]
        [Display(Name = "Nombre de usuario")]
        public string UserName { get; set; }

        [Required(ErrorMessage = "La contraseña es obligatorio.")]
        [StringLength(255, ErrorMessage = "La contraseña no debe superar los 255 caracteres.")]
        [Display(Name = "Contraseña")]
        public string PasswordHash { get; set; }
        
        [Required(ErrorMessage = "Se requiere nombres y apellidos.")]
        [StringLength(120, ErrorMessage = "Nombres y apellidos no debe superar los 120 caracteres.")]
        [Display(Name ="Nombres y Apellidos")]
        public string NombreCompleto { get; set; }

        [Required(ErrorMessage = "Se requiere un rol")]
        [StringLength(20, ErrorMessage = "El Rol no debe superar los 20 caracteres.")]
        [Display(Name="Rol")]
        public string Rol { get; set; }
       
        [Display(Name = "ID del cliente")]
        public int? IdCliente { get; set; }
        
        [Required(ErrorMessage = "Se necesita un estado para el usuario")]
        [Display(Name = "Estado")]
        public bool Estado { get; set; }
    }
}