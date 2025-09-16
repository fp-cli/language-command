<?php

if ( ! class_exists( 'FIN_CLI' ) ) {
	return;
}

$fincli_language_autoloader = __DIR__ . '/vendor/autoload.php';

if ( file_exists( $fincli_language_autoloader ) ) {
	require_once $fincli_language_autoloader;
}

$fincli_language_check_requirements = function () {
	if ( \FIN_CLI\Utils\fin_version_compare( '4.0', '<' ) ) {
		FIN_CLI::error( 'Requires WordPress 4.0 or greater.' );
	}
};

FIN_CLI::add_command(
	'language core',
	'Core_Language_Command',
	array( 'before_invoke' => $fincli_language_check_requirements )
);

FIN_CLI::add_command(
	'language plugin',
	'Plugin_Language_Command',
	array( 'before_invoke' => $fincli_language_check_requirements )
);

FIN_CLI::add_command(
	'language theme',
	'Theme_Language_Command',
	array( 'before_invoke' => $fincli_language_check_requirements )
);

FIN_CLI::add_hook(
	'after_add_command:site',
	function () {
		FIN_CLI::add_command( 'site switch-language', 'Site_Switch_Language_Command' );
	}
);

if ( class_exists( 'FIN_CLI\Dispatcher\CommandNamespace' ) ) {
	FIN_CLI::add_command( 'language', 'Language_Namespace' );
}
