clc;
clear;
close all;
%TP/Traitement de l'image

%Partie 1: 



%Question 1.1

%En appliquant la formule N_r = ((rmax - rmin )/delta_r ) + 1 avec N le nb de
%valeurs discrètes, on trouve 50 ( arrondi à l'entier inf ) pour delta_r =
%2 et 199 pour delta_r = 0.5

%Question 1.2

%Le nb de cercles total qu'on peut décrire avec ces trois variables est 
%N_total = N_r*N_c*N_rad ( pour N_c et N_rad mêmes calculs que
%précédemment ) et on obtient N_total = 100*100*137

%Question 1.3

%Les indices correspondent aux positions dans les valeurs discrètes. Comme
%delta_r = 1 et r commence à 1, la i-ème valeur de r est r = i. Même
%raisonnement pour c. Pour delta_rad = 1 ( initial ) mais rad commence à 5
%=> la k-ieme valeur de rad est rad = 5 + (k-1) 
%acc(1,1,1) = cercle de coord (1,1,5)
%acc(10,7,30) = cercle de coord (10,7,34)

%Question 1.4

%k = (rad-5) + 1 => k = 9. On a toujours r = i et c = j. Donc la case de
%l'accumulateur associé au cercle (40,40,13) est (40,40,9)

%Question 2.2

img = double(imread('four.png')); % On commence par lire l'image

rmin=1;
rmax=100;
delta_r=1;

cmin=1;
cmax=100;
delta_c=1;

rad_min=5;
rad_max=100*sqrt(2);
%delta_rad=1;%en mettant delta_rad à 1 la résolution n'est pas bonne pour
%la détection des centres des cercles de notre image
delta_rad=0.5;

r = rmin:delta_r:rmax;
c = cmin:delta_c:cmax;

I_x = zeros(rmax,cmax);
I_y = zeros(rmax,cmax);
Magn = zeros(rmax,cmax);
edges = zeros(rmax,cmax);%Matrice qui va stocker uniquement les valeurs de contours

t=0.05; %on ajustera après

%Valeurs utiles pour construire notre accumulateur
N_r = ((rmax-rmin)/delta_r)+1;
N_c = ((cmax-cmin)/delta_c)+1;
N_rad = round((rad_max-rad_min)/delta_rad)+1;%on force pour que N_rad soit un entier -> utile pour plus tard avec l'initialisation de l'accumulateur

%j'ai remarqué qu'entre 0.01 et 0.2 on détecte bien les contours de
%l'image. Note : quand on a t trop grand on détecte pas tous les contours
%de l'img. Quand t trop petit, on détecte 'trop' -> apparition de nouveau
%contours qui n'était pas présents initialement sur l'img

for j = cmin+1:cmax-1
    for i = rmin+1:rmax-1
        I_x(i,j)=img(i+1,j)-img(i-1,j);
        I_y(i,j)=img(i,j+1)-img(i,j-1);
        Magn(i,j)=sqrt(I_x(i,j)*I_x(i,j) + I_y(i,j)*I_y(i,j));

    end
end

%Question 2.3

for j=cmin+1:cmax-1
    for i = rmin+1:rmax-1
        if(Magn(i,j)>t*max(Magn(:)))% ici t*max(Magn(:) est notre valeur de seuil
            edges(i,j) = 1;%on ne garde que les contours de l'image four.png
        end
    end
end

imshow(edges);

%On initialise le tableau tridimensionnel acc qui associe à la case (i,j,k)
%le cercle situé à la i-eme val de r, la j-ieme val de c et la k-ieme val
%de rad

%Question 2.4

acc=zeros(N_r,N_c,N_rad);

%Question 2.5

for j=cmin+1:cmax-1%on fais d'abord une boucle pour parcourir lignes puis colonnes
    for i=rmin+1:rmax-1
        if (edges(i,j)==1)%on se concentre uniquement sur les valeurs de contours
            r=i;% on discrétise la valeur discrète de r à partir de l'indice i
            c=j;% on discrétise la valeur discrète de c à partir de l'indice j
            for c0=cmin:cmax%on considère tous les centres possibles
                for r0=rmin:rmax
                    rad=sqrt((r-r0)^2 + (c-c0)^2);%pour chaque paire de centre, valeurs, on calcule son rayon
                    k=round((rad-rad_min)/delta_rad)+1;%juste après on discrétise rad avec l'indice k ( cf Exo 1 )
                    

                    % Vérifier si il est préfèrable de mettre 'floor' ou
                    % 'round'....

                    if k>=1 && k<=N_rad%on limite les valeurs de k à celles imposées par l'accumulateur -> évite le dépassement
                        acc(r0, c0, k) = acc(r0, c0, k) + 1;%On incrémente l'accumulateur
                    end
                end
            end
        end
    end
end

%Question 2.6

%Normalisation importante car sinon l'algo ne détectera que les grands
%rayons qui auront naturellement plus de vote dus à leur superficie(les
%plus petits cercles seront ignorés )
for k = 1:N_rad
    rad_k = rad_min + (k-1)*delta_rad;
    acc(:,:,k) = acc(:,:,k) / rad_k;%on divise les nombres de votes de l'acc par le rayon pour normaliser et détecter les plus petits rayons de la même manière que les plus grands  
end

acc_voisins=zeros(3,3,3);
acc_max=zeros(N_r,N_c,N_rad);

for c0=cmin+1:cmax-1
    for r0=rmin+1:rmax-1
        for k=2:N_rad-1
            acc_voisins=acc(r0-1:r0+1, c0-1:c0+1, k-1:k+1);
            centre=acc_voisins(2,2,2);%on sauvegarde la valeur du centre car elle va être comparé plus tard dans la condition 'if'
            acc_voisins(2,2,2) = -inf; % enlever le centre
            %on rend le centre de acc_voisins le plus petit nb possible
            %comme ça la condition l'ignore à priori
            if centre >= max(acc_voisins(:))%on teste si la valeur au centre est sup aux 26 cases voisines
                acc_max(r0,c0,k)=centre;%le centre qui est le max devient la valeur du pixel de notre acc_max
            end
        end
    end
end


%Question 2.7

N = 6; %Paramètre qu'on ajustera

%Quand on fait N=5 le centre du petit cercle apparait. Il est donc 5e dans
%le classement des maximas détectés. En dessous le petit cercle n'est pas
%détecté
acc_max_sans_bruit=zeros(N_r,N_c,N_rad);
acc_max_original = acc_max;   %sauvegarde pour affichage "avec bruit"

for l=1:N
    valeur_max=max(acc_max(:));
    found=0;
    for j=cmin:cmax
        for i=rmin:rmax
            for k=1:N_rad
                if(acc_max(i,j,k)==valeur_max)
                    acc_max_sans_bruit(i,j,k)=acc_max(i,j,k);
                    acc_max(i,j,k)=0;
                    found = 1;%cette ligne est important car si jamais une valeur de maximas apparait plusieurs fois on ne la prend qu'une seule fois
                    break;
                end
            end
            if(found), break; end
        end
        if(found), break; end
    end
end



%Affichage des contours
imshow(edges);



%Affichage de tous les maximas locaux de l'acc, y compris les petits
%maximas dus au bruit
acc_max_2D = max(acc_max_original, [], 3);


figure;
imagesc(acc_max_2D);
colorbar;
title('Maxima locaux de l accumulateur');


%Affichage des N maximas de laccumulateur ( sans les petits maximas dus aubruit )
%acc_max_sans_bruit_2D = max(acc_max_sans_bruit, [], 3);


%figure;
%imagesc(acc_max_sans_bruit_2D);
%colorbar;
%title('Maxima globaux de l accumulateur');

acc_max_sans_bruit_2D = max(acc_max_sans_bruit, [], 3);%on prend le maximum selon la 3e dimension qui est le rayon

[row, col] = find(acc_max_sans_bruit_2D > 0);%cherche les positions qui ne sont pas nulles

rad = zeros(size(row));%on créer un vecteur vide pour stocker les rayons

for i=1:length(row)
    [~, k] = max(acc_max_sans_bruit(row(i), col(i), :));%on identifie tous les rayons possibles pour le centre détecté
    rad(i) = rad_min + (k-1)*delta_rad;%notre rayon est discrétisé
end


showCircle(row, col, rad, img);

%Partie 2:


%Exercice 3 : Détecteur de Harris

%Question 3.1

