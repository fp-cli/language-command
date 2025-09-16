<?php

class Site_Switch_Language_Command extends FIN_CLI\CommandWithTranslation {
	protected $obj_type = 'core';

	/**
	 * Activates a given language.
	 *
	 * ## OPTIONS
	 *
	 * <language>
	 * : Language code to activate.
	 *
	 * ## EXAMPLES
	 *
	 *     $ fin site switch-language ja
	 *     Success: Language activated.
	 *
	 * @throws FIN_CLI\ExitException
	 */
	public function __invoke( $args, $assoc_args ) {
		list( $language_code ) = $args;

		$available = $this->get_installed_languages();

		if ( ! in_array( $language_code, $available, true ) ) {
			FIN_CLI::error( 'Language not installed.' );
		}

		if ( 'en_US' === $language_code ) {
			$language_code = '';
		}

		if ( get_locale() === $language_code ) {
			FIN_CLI::warning( "Language '{$language_code}' already active." );

			return;
		}

		update_option( 'FINLANG', $language_code );

		FIN_CLI::success( 'Language activated.' );
	}
}
