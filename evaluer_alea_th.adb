with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;
with Ada.Command_Line;       use Ada.Command_Line;
with Alea;
with TH;

-- Évaluer la qualité du générateur aléatoire et les TH.
procedure Evaluer_Alea_TH is


   -- Afficher l'usage.
   procedure Afficher_Usage is
   begin
      New_Line;
      Put_Line ("Usage : " & Command_Name & " Borne Taille");
      New_Line;
      Put_Line ("   Borne  : les nombres sont tirés dans l'intervalle 1..Borne (Borne > 1)");
      Put_Line ("   Taille : la taille de l'échantillon (Taille > 1)");
      New_Line;
   end Afficher_Usage;


   -- Afficher le Nom et la Valeur d'une variable.
   -- La Valeur est affichée sur la Largeur_Valeur précisée.
   procedure Afficher_Variable (Nom : in String ; Valeur : in Integer ; Largeur_Valeur : in Integer := 1) is
   begin
      Put (Nom);
      Put (" : ");
      Put (Valeur, Largeur_Valeur);
      New_Line;
   end Afficher_Variable;


   -- Convertir le Texte d'un argument en entier.
   -- Valide indique si la conversion a réussi (sinon Valeur vaut 0).
   procedure Convertir_En_Entier (Texte : in String ; Valeur : out Integer ; Valide : out Boolean) is
   begin
      Valeur := Integer'Value (Texte);
      Valide := True;
   exception
      when Constraint_Error =>
         Valeur := 0;
         Valide := False;
   end Convertir_En_Entier;


   -- Évaluer la qualité du générateur de nombre aléatoire Alea sur un
   -- intervalle donné en calculant les fréquences absolues minimales et
   -- maximales des entiers obtenus lors de plusieurs tirages aléatoires.
   --
   -- Paramètres :
   --    Borne: in Entier    -- le nombre aléatoire est dans 1..Borne
   --    Taille: in Entier   -- nombre de tirages (taille de l'échantillon)
   --    Min, Max: out Entier -- fréquence minimale et maximale
   --
   -- Nécessite :
   --    Borne > 1
   --    Taille > 1
   --
   -- Assure : -- poscondition peu intéressante !
   --    0 <= Min Et Min <= Taille
   --    0 <= Max Et Max <= Taille
   --    Min /= Max ==> Min + Max <= Taille
   --
   -- Remarque : un entier de 1..Borne qui n'est jamais tiré a une fréquence
   -- nulle : Min vaut alors 0.
   procedure Calculer_Statistiques (
      Borne    : in Integer;   -- borne supérieure de l'intervalle de tirage
      Taille   : in Integer;   -- taille de l'échantillon
      Min, Max : out Integer   -- fréquences minimale et maximale
   ) with
      Pre => Borne > 1 and Taille > 1,
      Post => 0 <= Min and Min <= Taille
         and 0 <= Max and Max <= Taille
         and (if Min /= Max then Min + Max <= Taille)
   is
      package Mon_Alea is
         new Alea (1, Borne);
      use Mon_Alea;

      -- Fonction de hachage : l'identité.
      function Identite (Cle : in Integer) return Integer is
      begin
         return Cle;
      end Identite;

      -- Fréquences : la clé est un nombre tiré, la valeur sa fréquence.
      package Frequences is
         new TH (T_Cle => Integer, T_Valeur => Integer, Capacite => 1000, Hachage => Identite);
      use Frequences;

      Sda : T_TH;   -- fréquence de chaque nombre déjà tiré
      Nombre : Integer;   -- nombre tiré

      -- Mettre à jour Min et Max avec la Frequence d'un nombre tiré.
      procedure Mettre_A_Jour_Min_Max (Nombre_Tire : in Integer ; Frequence : in Integer) is
         pragma Unreferenced (Nombre_Tire);
      begin
         if Frequence < Min then
            Min := Frequence;
         else
            null;
         end if;

         if Frequence > Max then
            Max := Frequence;
         else
            null;
         end if;
      end Mettre_A_Jour_Min_Max;

      procedure Calculer_Min_Max is
         new Faire_Pour_Chaque (Traiter => Mettre_A_Jour_Min_Max);

   begin
      -- Tirer les nombres et compter leurs fréquences.
      Initialiser (Sda);
      for I in 1 .. Taille loop
         Get_Random_Number (Nombre);
         if Cle_Presente (Sda, Nombre) then
            Enregistrer (Sda, Nombre, La_Valeur (Sda, Nombre) + 1);
         else
            Enregistrer (Sda, Nombre, 1);
         end if;
      end loop;

      -- Calculer les fréquences minimale et maximale des nombres tirés.
      Min := Taille;
      Max := 0;
      Calculer_Min_Max (Sda);

      -- Les nombres de 1..Borne jamais tirés ont une fréquence nulle.
      if Frequences.Taille (Sda) < Borne then
         Min := 0;
      else
         null;
      end if;

      Detruire (Sda);
   end Calculer_Statistiques;


   Min, Max : Integer;          -- fréquence minimale et maximale d'un échantillon
   Borne : Integer;             -- les nombres aléatoires sont tirés dans 1..Borne
   Taille : Integer;            -- nombre de tirages aléatoires
   Borne_Valide : Boolean;      -- Borne est-il un entier ?
   Taille_Valide : Boolean;     -- Taille est-il un entier ?

begin
   if Argument_Count /= 2 then
      Put_Line ("Erreur : il faut exactement deux arguments, Borne et Taille.");
      Afficher_Usage;
   else
      -- Récupérer les arguments de la ligne de commande
      Convertir_En_Entier (Argument (1), Borne, Borne_Valide);
      Convertir_En_Entier (Argument (2), Taille, Taille_Valide);

      -- Vérifier les arguments avant d'appeler Calculer_Statistiques
      if not Borne_Valide then
         Put_Line ("Erreur : Borne doit être un entier (reçu : """ & Argument (1) & """).");
         Afficher_Usage;
      elsif not Taille_Valide then
         Put_Line ("Erreur : Taille doit être un entier (reçu : """ & Argument (2) & """).");
         Afficher_Usage;
      elsif Borne <= 1 then
         Put_Line ("Erreur : Borne doit être strictement supérieure à 1 (reçu : " & Argument (1) & ").");
         Afficher_Usage;
      elsif Taille <= 1 then
         Put_Line ("Erreur : Taille doit être strictement supérieure à 1 (reçu : " & Argument (2) & ").");
         Afficher_Usage;
      else
         -- Afficher les valeurs de Borne et Taille
         Afficher_Variable ("Borne ", Borne);
         Afficher_Variable ("Taille", Taille);

         Calculer_Statistiques (Borne, Taille, Min, Max);

         -- Afficher les fréquences Min et Max
         Afficher_Variable ("Min", Min);
         Afficher_Variable ("Max", Max);
      end if;
   end if;
end Evaluer_Alea_TH;
