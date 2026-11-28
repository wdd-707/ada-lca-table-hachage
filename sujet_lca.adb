with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;
with Ada.Strings.Unbounded;  use Ada.Strings.Unbounded;
with LCA;

-- Insérer ("un", 1) puis ("deux", 2) dans une LCA et l'afficher :
-- -->["un" : 1]-->["deux" : 2]--E
procedure Sujet_LCA is

   package LCA_String_Integer is
      new LCA (T_Cle => Unbounded_String, T_Valeur => Integer);
   use LCA_String_Integer;


   -- Afficher une clé entre guillemets.
   procedure Afficher_Cle (Cle : in Unbounded_String) is
   begin
      Put ("""" & To_String (Cle) & """");
   end Afficher_Cle;


   -- Afficher une valeur sans espace devant.
   procedure Afficher_Valeur (Valeur : in Integer) is
   begin
      Put (Valeur, 1);
   end Afficher_Valeur;


   procedure Afficher_LCA is
      new Afficher_Debug (Afficher_Cle => Afficher_Cle, Afficher_Donnee => Afficher_Valeur);


   Sda : T_LCA;

begin
   Initialiser (Sda);

   Enregistrer (Sda, To_Unbounded_String ("un"), 1);
   Enregistrer (Sda, To_Unbounded_String ("deux"), 2);

   Afficher_LCA (Sda);

   Detruire (Sda);
end Sujet_LCA;
