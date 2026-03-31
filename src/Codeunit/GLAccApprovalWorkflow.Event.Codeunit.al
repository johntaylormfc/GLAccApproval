codeunit 50200 "G/L Account Approval WFlow Event"
{
    // ============================================================
    // G/L Account Approval Workflow Events
    //
    // Registers workflow events for G/L Account approval using
    // the standard Business Central Workflow framework.
    // ============================================================

    Permissions = tabledata "Workflow Event" = rimd,
                  tabledata "Workflow Codeunit" = rimd,
                  tabledata "Workflow Step Argument" = rimd;

    [WorkflowEvent(50100, '"G/L Account - Approval Requested"')]
    procedure OnGLAccApprovalRequested(RecRef: RecordRef): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        exit(RecRef.Number = DATABASE::"G/L Account");
    end;

    [WorkflowEvent(50101, '"G/L Account - Approval Cancelled"')]
    procedure OnGLAccApprovalCancelled(RecRef: RecordRef): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        exit(RecRef.Number = DATABASE::"G/L Account");
    end;

    [WorkflowEvent(50102, '"G/L Account - Approval Approved"')]
    procedure OnGLAccApprovalApproved(RecRef: RecordRef): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        exit(RecRef.Number = DATABASE::"G/L Account");
    end;

    [WorkflowEvent(50103, '"G/L Account - Approval Rejected"')]
    procedure OnGLAccApprovalRejected(RecRef: RecordRef): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        exit(RecRef.Number = DATABASE::"G/L Account");
    end;

    [WorkflowEvent(50104, '"G/L Account - Approval Delegated"')]
    procedure OnGLAccApprovalDelegated(RecRef: RecordRef): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        exit(RecRef.Number = DATABASE::"G/L Account");
    end;

    [WorkflowResponse(50100, '"Create G/L Account Approval Request"')]
    procedure CreateGLAccApprovalRequest(RecRef: RecordRef; var xRecRef: RecordRef; FieldSet: Record "Field"; var ResponseRequired: Boolean): Boolean
    var
        GLAcc: Record "G/L Account";
        ApprovalMgt: Codeunit "Approval Mgt.";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        RecRef2: RecordRef;
    begin
        if RecRef.Number <> DATABASE::"G/L Account" then
            exit(false);

        RecRef2.GetTable(GLAcc);
        if ApprovalMgt.CheckApprovalPossible(RecRef2) then begin
            ApprovalMgt.TrySendApprovalRequest(RecRef2);
            exit(true);
        end;
        exit(false);
    end;

    [WorkflowResponse(50101, '"Set G/L Account to Pending Approval"')]
    procedure SetGLAccToPending(RecRef: RecordRef; var xRecRef: RecordRef; FieldSet: Record "Field"; var ResponseRequired: Boolean): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        if RecRef.Number <> DATABASE::"G/L Account" then
            exit(false);

        RecRef.SetTable(GLAcc);
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::"Pending Approval";
        GLAcc.Modify();
        RecRef.GetTable(GLAcc);
        exit(true);
    end;

    [WorkflowResponse(50102, '"Set G/L Account to Approved"')]
    procedure SetGLAccToApproved(RecRef: RecordRef; var xRecRef: RecordRef; FieldSet: Record "Field"; var ResponseRequired: Boolean): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        if RecRef.Number <> DATABASE::"G/L Account" then
            exit(false);

        RecRef.SetTable(GLAcc);
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::Approved;
        GLAcc."Last Approved Name" := GLAcc.Name;
        GLAcc."Last Approved Search Name" := GLAcc."Search Name";
        GLAcc."Last Approved Account Type" := GLAcc."Account Type";
        GLAcc."Last Approved Income/Balance" := GLAcc."Income/Balance";
        GLAcc."Last Approved Direct Posting" := GLAcc."Direct Posting";
        GLAcc."Last Approved Blocked" := GLAcc.Blocked;
        GLAcc."Last Approved Debit/Credit" := GLAcc."Debit/Credit";
        GLAcc."Last Approved Gen. Posting Type" := GLAcc."Gen. Posting Type";
        GLAcc."Last Approved Account Category" := GLAcc."Account Category";
        GLAcc."Last Approved Account Subcategory" := GLAcc."Account Subcategory";
        GLAcc.Modify();
        RecRef.GetTable(GLAcc);
        exit(true);
    end;

    [WorkflowResponse(50103, '"Set G/L Account to Open"')]
    procedure SetGLAccToOpen(RecRef: RecordRef; var xRecRef: RecordRef; FieldSet: Record "Field"; var ResponseRequired: Boolean): Boolean
    var
        GLAcc: Record "G/L Account";
    begin
        if RecRef.Number <> DATABASE::"G/L Account" then
            exit(false);

        RecRef.SetTable(GLAcc);
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::Open;
        GLAcc.Modify();
        RecRef.GetTable(GLAcc);
        exit(true);
    end;

    [WorkflowResponse(50104, '"Send G/L Account Approval Notif"')]
    procedure SendGLAccApprovalNotification(RecRef: RecordRef; var xRecRef: RecordRef; FieldSet: Record "Field"; var ResponseRequired: Boolean): Boolean
    var
        GLAcc: Record "G/L Account";
        ApprovalEntry: Record "Approval Entry";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
        RecRef2: RecordRef;
    begin
        if RecRef.Number <> DATABASE::"G/L Account" then
            exit(false);

        RecRef2.GetTable(GLAcc);
        ApprovalEntry.SetRange("Record ID", GLAcc.RecordId);
        ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
        if ApprovalEntry.FindFirst() then
            ApprovalsMgmt.SendApprovalNotification(ApprovalEntry);
        exit(true);
    end;

    procedure RegisterGLAccWorkflowEvents()
    var
        WorkflowEvent: Record "Workflow Event";
        WorkflowCodeunit: Record "Workflow Codeunit";
    begin
        // Register codeunit
        if not WorkflowCodeunit.Get(50200, CODEUNIT::"G/L Account Approval WFlow Event") then begin
            WorkflowCodeunit.Init();
            WorkflowCodeunit."Codeunit ID" := CODEUNIT::"G/L Account Approval WFlow Event";
            WorkflowCodeunit.Name := 'G/L Account Approval Workflow Events';
            WorkflowCodeunit.Insert();
        end;
    end;

    procedure UnregisterGLAccWorkflowEvents()
    var
        WorkflowCodeunit: Record "Workflow Codeunit";
    begin
        WorkflowCodeunit.Get(CODEUNIT::"G/L Account Approval WFlow Event");
        WorkflowCodeunit.Delete();
    end;
}
