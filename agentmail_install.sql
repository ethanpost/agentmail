/*
  AgentMail Installation:

  Network ACL must be setup for the schema that will own the agentmail package.
  Please review andrun run_as_admin.sql as a DBA to setup the ACL.

  - Edit agentmail_config.sql to provide your desired/required values.

  Alternatively, for greater security, create your own secrets.sql file,
  define and compile the agentmail_config package with your preferred settings there,
  and reference that file in your deployment workflow.

  Example secrets.sql usage:
      create or replace package agentmail_config as
          foo VARCHAR2(4000) := 'bar';
      end agentmail_config;
      /

  ***Make sure you add secrets.sql to your gitignore file.**

*/
set define off;

@agentmail_config.sql
@agentmail_utils.sql
@agentmail_schema.sql
@agentmail_pkh.sql
@agentmail_pkb.sql
@agentmail_post.sql
prompt Ignore an error if this file does not exist, it is optional.
@secrets.sql

prompt
prompt ===========================================================================
prompt === IMPORTANT: Update the DEFAULT AgentMail API token for authentication! ===
prompt ===========================================================================
prompt
prompt After installation, set your API key in the agentmail_api_token table:
prompt Example:
prompt
prompt   UPDATE agentmail_api_token
prompt      SET token_value = 'YOUR_API_KEY_HERE'
prompt    WHERE token_name = 'DEFAULT';
prompt


