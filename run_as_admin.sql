
-- ============================================================
-- IMPORTANT: The following steps MUST be run as a DBA or user 
-- with sufficient privileges (typically a database administrator).
-- ============================================================
-- These statements grant network ACL permissions so 
-- AgentMail can connect to the AgentMail API over HTTPS.
-- ============================================================


PROMPT *******************************************************************
PROMPT *                                                                 *
PROMPT *  >>> IMPORTANT: Set the &principal variable below to the schema *
PROMPT *      that owns the AGENTMAIL package and run this script as DBA.*
PROMPT *                                                                 *
PROMPT *  EXAMPLE:                                                       *
PROMPT *    define principal = 'MY_AGENTMAIL_SCHEMA'                     *
PROMPT *                                                                 *
PROMPT *  See README.md: "Grant network access" for details.             *
PROMPT *******************************************************************

define principal = 'USER_WHO_OWNS_AGENTMAIL';

BEGIN
  DBMS_NETWORK_ACL_ADMIN.CREATE_ACL(
    acl         => 'agentmail_http_acl.xml',
    description => 'Allow AgentMail package to fetch attachment download URLs',
    principal   => '&principal',  
    is_grant    => TRUE,
    privilege   => 'connect'
  );
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -29466 THEN NULL; 
    ELSE RAISE;
    END IF;
END;
/

BEGIN
  DBMS_NETWORK_ACL_ADMIN.ADD_PRIVILEGE(
    acl       => 'agentmail_http_acl.xml',
    principal => '&principal',
    is_grant  => TRUE,
    privilege => 'resolve'
  );
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -29465 THEN NULL; 
    ELSE RAISE;
    END IF;
END;
/

BEGIN
  DBMS_NETWORK_ACL_ADMIN.ASSIGN_ACL(
    acl  => 'agentmail_http_acl.xml',
    host => 'api.agentmail.to'
  );
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -29464 THEN NULL; -- host already assigned
    ELSE RAISE;
    END IF;
END;
/

BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host       => 'api.agentmail.to',
    lower_port => 443,
    upper_port => 443,
    ace        => xs$ace_type(
                    privilege_list => xs$name_list('http'),
                    principal_name => '&principal',
                    principal_type => xs_acl.ptype_db
                  )
  );
END;
/

BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host       => 'storage.agentmail.to', 
    lower_port => 443,
    upper_port => 443,
    ace        => xs$ace_type(
                    privilege_list => xs$name_list('http'),
                    principal_name => '&principal',
                    principal_type => xs_acl.ptype_db
                  )
  );
END;
/

BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host       => 'cdn.agentmail.to',
    lower_port => 443,
    upper_port => 443,
    ace        => xs$ace_type(
                    privilege_list => xs$name_list('http'),
                    principal_name => '&principal',
                    principal_type => xs_acl.ptype_db
                  )
  );
END;
/

SELECT host,
       lower_port,
       upper_port,
       principal,
       privilege,
       grant_type
FROM   dba_host_aces
WHERE  principal IN ('&principal')
ORDER  BY principal, host, lower_port, upper_port, privilege;