
set define off;

-- AgentMail integration test harness.
-- Assumes package AGENTMAIL and its tables exist (see dev.sql).

CREATE OR REPLACE PACKAGE agentmail_test AS

  PROCEDURE smoke_list_messages(
    p_inbox_id      IN VARCHAR2
  );

  PROCEDURE smoke_get_latest_message(
    p_inbox_id IN VARCHAR2 DEFAULT NULL
  );

  PROCEDURE smoke_reply_latest_message(
    p_inbox_id IN VARCHAR2 DEFAULT NULL,
    p_text     IN CLOB     DEFAULT 'Test reply from agentmail_test.reply_latest_message'
  );

  PROCEDURE smoke_download_latest_attachment(
    p_inbox_id IN VARCHAR2 DEFAULT NULL
  );

  PROCEDURE smoke_list_inboxes(
    p_limit IN NUMBER DEFAULT NULL
  );

  PROCEDURE run_all(
    p_inbox_id      IN VARCHAR2);

END agentmail_test;
/

CREATE OR REPLACE PACKAGE BODY agentmail_test AS

  FUNCTION get_latest_received_message RETURN VARCHAR2 IS
    l_message_id agentmail_messages.message_id%TYPE;
  BEGIN
    SELECT MAX(message_id) KEEP (DENSE_RANK LAST ORDER BY NVL(timestamp_, created_at) NULLS LAST)
      INTO l_message_id
      FROM agentmail_messages m
     WHERE m.labels IS NOT NULL
       AND (',' || REPLACE(REPLACE(REPLACE(REPLACE(m.labels, '[', ''), ']', ''), '"', ''), ' ', '') || ','
            LIKE '%,received,%');

    RETURN l_message_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END get_latest_received_message;

  PROCEDURE print_last IS
  BEGIN
    dbms_output.put_line('status_code=' || NVL(TO_CHAR(agentmail.last_status_code), 'NULL'));
    IF agentmail.last_response_message IS NOT NULL THEN
      dbms_output.put_line('message=' || dbms_lob.substr(agentmail.last_response_message, 4000, 1));
    END IF;
    IF agentmail.last_response_json IS NOT NULL THEN
      dbms_output.put_line('json=' || dbms_lob.substr(agentmail.last_response_json, 4000, 1));
    END IF;
  END print_last;

  PROCEDURE smoke_list_messages(
    p_inbox_id      IN VARCHAR2
  ) IS
    l_after TIMESTAMP WITH TIME ZONE;
  BEGIN
    dbms_output.put_line('--- smoke_list_messages ---');
    l_after := CURRENT_TIMESTAMP - NUMTODSINTERVAL(9999, 'MINUTE');

    agentmail.list_messages(
      p_inbox_id => p_inbox_id,
      p_limit    => 100,
      p_after    => l_after
    );

    print_last;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('smoke_list_messages failed: ' || SQLERRM);
      print_last;
      RAISE;
  END smoke_list_messages;

  PROCEDURE smoke_get_latest_message(
    p_inbox_id IN VARCHAR2 DEFAULT NULL
  ) IS
    l_message_id agentmail_messages.message_id%TYPE;
  BEGIN
    dbms_output.put_line('--- smoke_get_latest_message ---');
    l_message_id := get_latest_received_message();

    IF l_message_id IS NULL THEN
      dbms_output.put_line('No messages found in AGENTMAIL_MESSAGES. Run smoke_list_messages first.');
      RETURN;
    END IF;

    agentmail.get_message(
      p_inbox_id   => p_inbox_id,
      p_message_id => l_message_id
    );

    print_last;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('smoke_get_latest_message failed: ' || SQLERRM);
      print_last;
      RAISE;
  END smoke_get_latest_message;

  PROCEDURE smoke_reply_latest_message(
    p_inbox_id IN VARCHAR2 DEFAULT NULL,
    p_text     IN CLOB     DEFAULT 'Test reply from agentmail_test.reply_latest_message'
  ) IS
    l_message_id agentmail_messages.message_id%TYPE;
  BEGIN
    dbms_output.put_line('--- smoke_reply_latest_message ---');
    l_message_id := get_latest_received_message();

    IF l_message_id IS NULL THEN
      dbms_output.put_line('No messages found in AGENTMAIL_MESSAGES. Run smoke_list_messages first.');
      RETURN;
    END IF;

    agentmail.reply_to_message(
      p_inbox_id   => p_inbox_id,
      p_message_id => l_message_id,
      p_text       => p_text,
      p_reply_all  => 'Y'
    );

    print_last;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('smoke_reply_latest_message failed: ' || SQLERRM);
      print_last;
      RAISE;
  END smoke_reply_latest_message;

  PROCEDURE smoke_download_latest_attachment(
    p_inbox_id IN VARCHAR2 DEFAULT NULL
  ) IS
    l_message_id    agentmail_messages.message_id%TYPE;
    l_attachment_id agentmail_attachments.attachment_id%TYPE;
  BEGIN
    dbms_output.put_line('--- smoke_download_latest_attachment ---');
    l_message_id := get_latest_received_message();

    IF l_message_id IS NULL THEN
      dbms_output.put_line('No messages found in AGENTMAIL_MESSAGES. Run smoke_list_messages first.');
      RETURN;
    END IF;

    -- Ensure attachments table is populated for this message (get_message refreshes)
    agentmail.get_message(
      p_inbox_id   => p_inbox_id,
      p_message_id => l_message_id
    );

    BEGIN
      SELECT attachment_id
        INTO l_attachment_id
        FROM (
          SELECT a.attachment_id
            FROM agentmail_attachments a
           WHERE a.message_id = l_message_id
           ORDER BY a.attachment_id
        )
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        dbms_output.put_line('No attachments found for message_id=' || l_message_id);
        RETURN;
    END;

    dbms_output.put_line('Calling get_attachment for message_id=' || l_message_id ||
                         ' attachment_id=' || l_attachment_id);

    agentmail.get_attachment(
      p_inbox_id      => p_inbox_id,
      p_message_id    => l_message_id,
      p_attachment_id => l_attachment_id
    );

    dbms_output.put_line('get_attachment completed. Result:');
    print_last;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('smoke_download_latest_attachment failed: ' || SQLERRM);
      print_last;
      RAISE;
  END smoke_download_latest_attachment;

  PROCEDURE smoke_list_inboxes(
    p_limit IN NUMBER DEFAULT NULL
  ) IS
  BEGIN
    dbms_output.put_line('--- smoke_list_inboxes ---');

    agentmail.list_inboxes(
      p_limit => p_limit
    );

    print_last;
  EXCEPTION
    WHEN OTHERS THEN
      dbms_output.put_line('smoke_list_inboxes failed: ' || SQLERRM);
      print_last;
      RAISE;
  END smoke_list_inboxes;

  PROCEDURE run_all(
    p_inbox_id      IN VARCHAR2) IS
    l_reply_text CLOB := 'Test reply from agentmail_test.run_all @ ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS');
  BEGIN
    dbms_output.put_line('=== agentmail_test.run_all ===');

    smoke_list_inboxes(
      p_limit => NULL
    );

    smoke_list_messages(
      p_inbox_id      => p_inbox_id
    );

    smoke_get_latest_message(
      p_inbox_id => p_inbox_id
    );

    smoke_reply_latest_message(
      p_inbox_id => p_inbox_id,
      p_text     => l_reply_text
    );

    smoke_download_latest_attachment(
      p_inbox_id => p_inbox_id
    );

    dbms_output.put_line('=== done ===');
  END run_all;

END agentmail_test;
/

begin
   agentmail_test.run_all(
    p_inbox_id => agentmail_config.test_inbox_id
  );
end;
/
