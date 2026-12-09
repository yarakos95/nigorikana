#!/usr/bin/env perl

ensure_path( 'TFMFONTS', './tfm//' );
ensure_path( 'VFFONTS', './vf//' );
ensure_path( 'OVFFONTS', './vf//' );

$latex = 'uplatex %O %S';
$dvipdf = 'dvipdfmx %O -o %D %S';
$pdf_mode = 3;

$go_mode = 3;
$clean_ext = 'dvi';
