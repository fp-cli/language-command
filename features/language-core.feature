Feature: Manage core translation files for a WordPress install

  @require-fin-4.0
  Scenario: Core translation CRUD
    Given a FIN install
    And an empty cache

    When I run `fin language core list --fields=language,english_name,status`
    Then STDOUT should be a table containing rows:
      | language  | english_name            | status        |
      | ar        | Arabic                  | uninstalled   |
      | en_AU     | English (Australia)     | uninstalled   |
      | en_CA     | English (Canada)        | uninstalled   |
      | en_GB     | English (UK)            | uninstalled   |
      | en_US     | English (United States) | active        |
      | ja        | Japanese                | uninstalled   |

    When I try `fin language core is-installed en_GB`
    Then the return code should be 1
    And STDERR should be empty

    When I try `fin language core is-installed en_AU`
    Then the return code should be 1
    And STDERR should be empty

    When I run `fin language core install en_GB`
    And I run `fin language core install en_AU`
    Then the fin-content/languages/admin-en_GB.po file should exist
    And the fin-content/languages/en_GB.po file should exist
    And the fin-content/languages/admin-en_AU.po file should exist
    And the fin-content/languages/en_AU.po file should exist
    And STDOUT should contain:
      """
      Success: Installed 1 of 1 languages.
      """
    And STDERR should be empty

    When I try `fin language core is-installed en_GB`
    Then the return code should be 0

    When I try `fin language core is-installed en_AU`
    Then the return code should be 0

    When I run `fin language core install en_CA ja`
    Then the fin-content/languages/admin-en_CA.po file should exist
    And the fin-content/languages/en_CA.po file should exist
    And the fin-content/languages/admin-ja.po file should exist
    And the fin-content/languages/ja.po file should exist
    And STDOUT should contain:
      """
      Success: Installed 2 of 2 languages.
      """
    And STDERR should be empty

    When I run `ls {SUITE_CACHE_DIR}/translation | grep core-default-`
    Then STDOUT should contain:
      """
      en_AU
      """
    And STDOUT should contain:
      """
      en_GB
      """

    When I try `fin language core install en_AU`
    Then STDOUT should be:
      """
      Language 'en_AU' already installed.
      Success: Installed 0 of 1 languages (1 skipped).
      """
    And STDERR should be empty
    And the return code should be 0

    When I run `fin language core list --fields=language,english_name,status`
    Then STDOUT should be a table containing rows:
      | language  | english_name     | status        |
      | ar        | Arabic           | uninstalled   |
      | en_GB     | English (UK)     | installed     |

    When I run `fin language core list --status=installed --format=count`
    Then STDOUT should be:
      """
      4
      """

    When I run `fin site switch-language en_GB`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --fields=language,english_name,update`
    Then STDOUT should be a table containing rows:
      | language  | english_name            | update   |
      | ar        | Arabic                  | none     |
      | en_AU     | English (Australia)     | none     |
      | en_CA     | English (Canada)        | none     |
      | en_US     | English (United States) | none     |
      | en_GB     | English (UK)            | none     |
      | ja        | Japanese                | none     |

    When I run `fin language core update`
    Then STDOUT should contain:
      """
      Success: Translations are up to date.
      """

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      en_GB
      """

    When I run `fin language core list --fields=language,english_name,status`
    Then STDOUT should be a table containing rows:
      | language  | english_name     | status        |
      | ar        | Arabic           | uninstalled   |
      | en_GB     | English (UK)     | active        |

    When I try `fin language core install en_AU --activate`
    Then STDERR should be empty
    And STDOUT should be:
      """
      Language 'en_AU' already installed.
      Success: Language activated.
      Success: Installed 0 of 1 languages (1 skipped).
      """
    And the return code should be 0

    When I try `fin language core install en_AU --activate`
    Then STDERR should contain:
      """
      Warning: Language 'en_AU' already active.
      """
    And STDOUT should contain:
      """
      Language 'en_AU' already installed.
      Success: Installed 0 of 1 languages (1 skipped).
      """
    And the return code should be 0

    When I try `fin language core install en_CA ja --activate`
    Then STDERR should be:
      """
      Error: Only a single language can be active.
      """
    And STDOUT should be empty
    And the return code should be 1

    When I run `fin site switch-language en_US`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --fields=language,english_name,status`
    Then STDOUT should be a table containing rows:
      | language  | english_name            | status        |
      | ar        | Arabic                  | uninstalled   |
      | en_US     | English (United States) | active        |
      | en_GB     | English (UK)            | installed     |

    When I try `fin site switch-language invalid_lang`
    Then STDERR should be:
      """
      Error: Language not installed.
      """
    And STDOUT should be empty
    And the return code should be 1

    When I run `fin language core uninstall en_GB`
    Then the fin-content/languages/admin-en_GB.po file should not exist
    And the fin-content/languages/en_GB.po file should not exist
    And the fin-content/languages/en_GB.l10n.php file should not exist
    And STDOUT should be:
      """
      Success: Language uninstalled.
      """

    When I run `fin language core uninstall en_CA ja`
    Then the fin-content/languages/admin-en_CA.po file should not exist
    And the fin-content/languages/en_CA.po file should not exist
    And the fin-content/languages/en_CA.l10n.php file should not exist
    And the fin-content/languages/admin-ja.po file should not exist
    And the fin-content/languages/ja.po file should not exist
    And the fin-content/languages/ja.l10n.php file should not exist
    And STDOUT should be:
      """
      Success: Language uninstalled.
      Success: Language uninstalled.
      """

    When I try `fin language core uninstall en_GB`
    Then STDERR should be:
      """
      Error: Language not installed.
      """
    And STDOUT should be empty
    And the return code should be 1

    When I run `fin language core install en_GB --activate`
    Then the fin-content/languages/admin-en_GB.po file should exist
    And the fin-content/languages/en_GB.po file should exist
    And STDOUT should contain:
      """
      Success: Language activated.
      Success: Installed 1 of 1 languages.
      """
    And STDERR should be empty

    When I try `fin language core install invalid_lang`
    Then STDERR should be:
      """
      Warning: Language 'invalid_lang' not available.
      """
    And STDOUT should be:
      """
      Language 'invalid_lang' not installed.
      Success: Installed 0 of 1 languages (1 skipped).
      """
    And the return code should be 0

  @require-fin-6.0 @require-php-7.2
  Scenario Outline: Core translation update in newer versions
    Given an empty directory
    And FIN files
    And a database
    And I run `fin core download --version=<original> --force`
    And fin-config.php
    And I run `fin core install --url='localhost:8001' --title='Test' --admin_user=fincli --admin_email=admin@example.com --admin_password=1`

    When I run `fin language core list --fields=language,status,update`
    Then STDOUT should be a table containing rows:
      | language | status      | update    |
      | ar       | uninstalled | none      |
      | en_CA    | uninstalled | none      |
      | en_US    | active      | none      |
      | ja       | uninstalled | none      |

    When I run `fin language core install en_CA ja`
    Then the fin-content/languages/admin-en_CA.po file should exist
    And the fin-content/languages/en_CA.po file should exist
    And the fin-content/languages/admin-ja.po file should exist
    And the fin-content/languages/ja.po file should exist
    And STDOUT should contain:
      """
      Success: Installed 2 of 2 languages.
      """
    And STDERR should be empty

    Given I try `fin core download --version=<update> --force`
    Then the return code should be 0
    And I run `fin core update-db`

    When I run `fin language core list --fields=language,status,update`
    Then STDOUT should be a table containing rows:
      | language | status      | update    |
      | ar       | uninstalled | none      |
      | en_CA    | installed   | available |
      | en_US    | active      | none      |
      | ja       | installed   | available |

    When I run `fin language core update --dry-run`
    Then STDOUT should contain:
      """
      Found 2 translation updates that would be processed
      """
    And STDOUT should contain:
      """
      Core
      """
    And STDOUT should contain:
      """
      WordPress
      """
    And STDOUT should contain:
      """
      <update>
      """
    And STDOUT should contain:
      """
      English (Canada)
      """
    And STDOUT should contain:
      """
      Japanese
      """

    Examples:
      | original | update |
      | 6.5      | 6.6    |
      | 6.6.1    | 6.7    |

  @require-fin-4.0
  Scenario: Don't allow active language to be uninstalled
    Given a FIN install

    When I run `fin language core install en_GB --activate`
    Then STDOUT should not be empty

    When I try `fin language core uninstall en_GB`
    Then STDERR should be:
      """
      Warning: The 'en_GB' language is active.
      """
    And STDOUT should be empty
    And the return code should be 0

  # This test downgrades to WordPress 5.6.14, but the SQLite plugin requires 6.0+
  @require-fin-5.7 @require-mysql
  Scenario: Ensure correct language is installed for FIN version
    Given a FIN install
    And I try `fin theme install twentytwentyone`
    And I run `fin theme activate twentytwentyone`
    And an empty cache
    And I run `fin core download --version=5.6.14 --force`

    # PHP 8.2+ will show a warning for old WordPress core version.
    When I try `fin language core install nl_NL`
    Then STDOUT should contain:
      """
      Downloading translation from https://downloads.wordpress.org/translation/core/5.6.14
      """
    And STDOUT should contain:
      """
      Success: Installed 1 of 1 languages.
      """
    And the return code should be 0

  # This test downgrades to WordPress 5.4.1, but the SQLite plugin requires 6.0+
  @require-fin-4.0 @require-mysql
  Scenario: Ensure upgrader output is in English
    Given a FIN install
    And I try `fin theme install twentytwentyone`
    And I run `fin theme activate twentytwentyone`
    And an empty cache
    And I run `fin core download --version=5.4.1 --force`
    And a disable_sidebar_check.php file:
      """
      <?php
      FIN_CLI::add_fin_hook( 'init', static function () {
        remove_action( 'after_switch_theme', '_fin_sidebars_changed' );
      } );
      """

    When I run `fin language core install de_DE --activate --require=disable_sidebar_check.php`
    Then STDOUT should contain:
      """
      Downloading translation from https://downloads.wordpress.org/translation/core/5.4.1/de_DE.zip
      """

    When I run `fin language core install nl_NL`
    Then STDOUT should contain:
      """
      Downloading translation from https://downloads.wordpress.org/translation/core/5.4.1/nl_NL.zip
      """
    And STDOUT should contain:
      """
      Installing the latest version
      """
    And STDOUT should not contain:
      """
      Lädt Übersetzung von https://downloads.wordpress.org/translation/core/5.4.1./nl_NL.zip
      """
    And STDOUT should not contain:
      """
      Die aktuelle Version wird installiert
      """

  @require-fin-4.0
  Scenario: Show correct active language after switching
    Given a FIN install
    And an empty cache

    When I try `fin language core is-installed en_US`
    Then the return code should be 0

    When I run `fin language core install de_DE`
    Then the fin-content/languages/admin-de_DE.po file should exist
    And the fin-content/languages/de_DE.po file should exist
    And STDOUT should contain:
      """
      Success: Installed 1 of 1 languages.
      """
    And STDERR should be empty

    When I try `fin language core is-installed de_DE`
    Then the return code should be 0

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      en_US
      """

    When I run `fin site switch-language de_DE`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      de_DE
      """

    When I run `fin site switch-language en_US`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      en_US
      """

  @require-fin-4.0
  Scenario: Switch to formal language variant
    Given a FIN install
    And an empty cache

    When I run `fin language core install de_DE_formal`
    Then the fin-content/languages/admin-de_DE_formal.po file should exist
    And the fin-content/languages/de_DE_formal.po file should exist
    And STDOUT should contain:
      """
      Success: Installed 1 of 1 languages.
      """
    And STDERR should be empty

    When I try `fin language core is-installed de_DE_formal`
    Then the return code should be 0

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      en_US
      """

    When I run `fin site switch-language de_DE_formal`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      de_DE_formal
      """

    When I run `fin site switch-language en_US`
    Then STDOUT should be:
      """
      Success: Language activated.
      """

    When I run `fin language core list --field=language --status=active`
    Then STDOUT should be:
      """
      en_US
      """

  @require-fin-4.0
  Scenario: List languages by multiple statuses
    Given a FIN install
    And an empty cache
    And I run `fin language core install nl_NL`

    When I run `fin language core list --fields=language,status --status=active,installed`
    Then STDOUT should be a table containing rows:
        | language  | status     |
        | en_US     | active     |
        | nl_NL     | installed  |
    And STDERR should be empty
