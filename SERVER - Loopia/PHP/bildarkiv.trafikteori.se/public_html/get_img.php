<?php
// Exempel på anrop:    https://bildarkiv.trafikappar.se/get_img.php?name=avfart.jpg

// Ange rätt Content-Type för bilden
header('Content-Type: image/jpeg');

// include 'functions_2024.php';

$img_name = $_GET['name'];
$img_path = '../jpg/';

// Läs in och returnera bildfilen
readfile($img_path . $img_name);
?>
