# Mes notes de mise en oeuvre Yocto

pour utiliser bitbake-setup de façon reproductible, il faut faire les modifs de préférence dans le fichier JSON de config, plutôt que de modifier les .conf des layers.

## Construction de cet environnement

L'environnement est construit en suivant le quick start de Yocto sur https://docs.yoctoproject.org/brief-yoctoprojectqs/index.html

Les étapes :

### Installation et init de bitbake

    python3 -m venv --clear ./bitbake-setup-venv
    . ./bitbake-setup-venv/bin/activate
    pip install bitbake-setup

    bitbake-setup init

j'ai choisi la LTS poky-wrynose

j'ai choisi l'option sstate (cache pour build plus rapide)

ajout du layer pour le raspberry pi :

le plus propre semble de l'ajouter dans un JSON de configuration pour bitbake-setup ; CLAUDE m'a fait le JSON rpi4-wrynose.conf.json qui ajoute le layer meta-raspberry.

Ensuite la commande :

    bitbake-setup init --non-interactive configs/rpi4-wrynose.conf.json rpi4 machine/raspberrypi4-64 distro/poky

initialise le build avec cette conf.

bitbake-setup affiche ensuite le nom du fichier à charger pour initialiser l'environnement de build :

    source bitbake-builds/rpi4-raspberrypi4-64-poky/build/init-build-env

## site.conf

site.conf contient la config spécifique au site : par exemple les instructions pour limiter le nombre de jobs de build en parallèle.

    BB_NUMBER_THREADS = "6"
    PARALLEL_MAKE = "-j 6"

site.conf est spécifique à ma machine, n'est pas distribué.

## Build

    bitbake core-image-minimal

## creation d'un layer
