create or replace package agentmail_config as
    -- Inbox used for some tests. Does not need to exist, test will create it if it doesn't.
    test_inbox_id VARCHAR2(4000) := 'xxxxxxxxxxxxxxxxxxxx';
    -- Default inbox used for all operations. Must exist.
    default_inbox_id VARCHAR2(4000) := 'xxxxxxxxxxxxxxxxxxxx';
end agentmail_config;
/
