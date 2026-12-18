<?php

$curl = curl_init();

$url = "https://api.scrape.do/?url=https%3A%2F%2Fwww.visions.ca&token=f9be05884d5e467cafd60aa09e4dcbcd734a80a2cfe";

curl_setopt($curl, CURLOPT_RETURNTRANSFER, true);
curl_setopt($curl, CURLOPT_HEADER, false);
curl_setopt($curl, CURLOPT_CUSTOMREQUEST, 'GET');
curl_setopt($curl, CURLOPT_URL, $url);
curl_setopt($curl, CURLOPT_HTTPHEADER, array(
    "Accept: */*",
));

$response = curl_exec($curl);

var_dump($response);

echo $response;
