with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;
with Ada.Strings.Unbounded;  use Ada.Strings.Unbounded;
with TH;

-- Créer une table de hachage de taille 11 (hachage = longueur de la clé),
-- y enregistrer 7 couples et l'afficher.
procedure Sujet_TH is

   -- Fonction de hachage : la longueur de la clé.
   function Longueur (Cle : in Unbounded_String) return Integer is
   begin
      return Length (Cle);
   end Longueur;


   package TH_String_Integer is
      new TH (T_Cle => Unbounded_String, T_Valeur => Integer,
              Capacite => 11, Hachage => Longueur);
   use TH_String_Integer;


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


   procedure Afficher_TH is
      new Afficher_Debug (Afficher_Cle => Afficher_Cle, Afficher_Donnee => Afficher_Valeur);


   Sda : T_TH;

begin
   Initialiser (Sda);

   Enregistrer (Sda, To_Unbounded_String ("un"), 1);
   Enregistrer (Sda, To_Unbounded_String ("deux"), 2);
   Enregistrer (Sda, To_Unbounded_String ("trois"), 3);
   Enregistrer (Sda, To_Unbounded_String ("quatre"), 4);
   Enregistrer (Sda, To_Unbounded_String ("cinq"), 5);
   Enregistrer (Sda, To_Unbounded_String ("quatre-vingt-dix-neuf"), 99);
   Enregistrer (Sda, To_Unbounded_String ("vingt-et-un"), 21);

   Afficher_TH (Sda);

   Detruire (Sda);
end Sujet_TH;
