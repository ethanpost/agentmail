/*
  Post-install: commit, run tests, insert default token placeholder, run secrets.
  Run after agentmail_pkb.sql.
*/
set define off;

commit;

@agentmail_test.sql

insert into agentmail_api_token (token_name, token_value) values ('DEFAULT', 'set_token_manually_after_install_by_updating_this_value');

-- Update the record above in your secrets file and make sure you add secrets.sql to your gitignore file.

@secrets.sql

-- begin
--    agentmail_test.run_all(
--       p_inbox_id => agentmail_config.test_inbox_id
--    );
-- end;
-- /
