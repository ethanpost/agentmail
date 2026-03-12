

-- Create a new inbox

create or replace procedure agentmail_test_suite_beta as    
    l_inbox_id agentmail_inboxes.inbox_id%TYPE := 'plsql-test-suite-beta';
begin
    -- agentmail.create_inbox(
    --     p_username => l_inbox_id
    -- );

    agentmail.send_message(
        p_inbox_id => l_inbox_id,
        p_subject => 'Beta Test Suite - Test Message',
        p_body => 'X',
        p_labels => label_array('x','y','z'),
        p_to_email => 'post.ethan@gmail.com'
    );

end agentmail_test_suite_beta;
/

exec agentmail_test_suite_beta;



