using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace FinanCoreMVC.Utils
{
    public class ConexionDB 
    {
        public static SqlConnection ObtenerConexion()
        {
            string cadena = ConfigurationManager.ConnectionStrings["CadenaFinanCore"].ConnectionString;
            return new SqlConnection(cadena);
        }
    }
}