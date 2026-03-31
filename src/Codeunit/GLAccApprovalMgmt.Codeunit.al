codeunit 50201 "G/L Account Approval Mgt."
{
    // ============================================================
    // G/L Account Approval Management
    //
    // Business logic for G/L Account approval. Integrates with
    // standard Business Central approval and workflow framework.
    // ============================================================

    Permissions = tabledata "G/L Account" = rimd,
                  tabledata "Approval Entry" = rimd,
                  tabledata "Approval Workflow Setup" = rimd;

    /// <summary>
    /// Called when approval is requested for a G/L Account.
    /// Sets the account status to Pending Approval.
    /// </summary>
    procedure OnSendGLAccForApproval(var GLAcc: Record "G/L Account"): Boolean
    begin
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::"Pending Approval";
        GLAcc."Approval Record ID" := GLAcc.RecordId;
        GLAcc.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Called when an approval request is cancelled.
    /// Resets the account status to Open.
    /// </summary>
    procedure OnCancelGLAccApproval(var GLAcc: Record "G/L Account"): Boolean
    begin
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::Open;
        GLAcc."Approval Record ID" := 0;
        GLAcc.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Called when an approval request is fully approved.
    /// Sets the account status to Approved and saves field snapshots.
    /// </summary>
    procedure OnApproveGLAcc(var GLAcc: Record "G/L Account"): Boolean
    begin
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
        GLAcc."Approval Record ID" := 0;
        GLAcc.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Called when an approval request is rejected.
    /// Resets the account status to Open.
    /// </summary>
    procedure OnRejectGLAcc(var GLAcc: Record "G/L Account"): Boolean
    begin
        GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::Open;
        GLAcc."Approval Record ID" := 0;
        GLAcc.Modify(true);
        exit(true);
    end;

    /// <summary>
    /// Validates whether a G/L Account can be sent for approval.
    /// </summary>
    procedure CanSendForApproval(GLAcc: Record "G/L Account"; var ErrorMessage: Text): Boolean
    var
        ApprovalEntry: Record "Approval Entry";
        WorkflowSetup: Record "Approval Workflow Setup";
    begin
        // Must be Open
        if GLAcc."GL Acc. Approval Status" <> GLAcc."GL Acc. Approval Status"::Open then begin
            ErrorMessage := 'G/L Account must be in Open status to request approval.';
            exit(false);
        end;

        // Must have a No.
        if GLAcc."No." = '' then begin
            ErrorMessage := 'G/L Account must have a number.';
            exit(false);
        end;

        // No pending approval entries
        ApprovalEntry.SetRange("Record ID", GLAcc.RecordId);
        ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
        if not ApprovalEntry.IsEmpty() then begin
            ErrorMessage := 'There is already a pending approval request for this G/L Account.';
            exit(false);
        end;

        // Workflow must exist for G/L Account
        if not WorkflowSetup.Get(DATABASE::"G/L Account") then begin
            ErrorMessage := 'No approval workflow has been set up for G/L Accounts.';
            exit(false);
        end;

        exit(true);
    end;

    /// <summary>
    /// Checks if the current user can approve/reject for a given G/L Account.
    /// </summary>
    procedure CanUserApprove(GLAcc: Record "G/L Account"): Boolean
    var
        ApprovalEntry: Record "Approval Entry";
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
    begin
        ApprovalEntry.SetRange("Record ID", GLAcc.RecordId);
        ApprovalEntry.SetFilter(Status, '%1', ApprovalEntry.Status::Pending);
        if ApprovalEntry.FindFirst() then
            exit(ApprovalsMgmt.IsCurrentUserApprover(ApprovalEntry) or
                 ApprovalsMgmt.IsCurrentUserInApprovalChain(ApprovalEntry));
        exit(false);
    end;

    /// <summary>
    /// Returns whether the given G/L Account has material changes
    /// compared to its last approved state.
    /// </summary>
    procedure HasMaterialChanges(GLAcc: Record "G/L Account"): Boolean
    begin
        exit(
            (GLAcc.Name <> GLAcc."Last Approved Name") or
            (GLAcc."Search Name" <> GLAcc."Last Approved Search Name") or
            (GLAcc."Account Type" <> GLAcc."Last Approved Account Type") or
            (GLAcc."Income/Balance" <> GLAcc."Last Approved Income/Balance") or
            (GLAcc."Direct Posting" <> GLAcc."Last Approved Direct Posting") or
            (GLAcc.Blocked <> GLAcc."Last Approved Blocked") or
            (GLAcc."Debit/Credit" <> GLAcc."Last Approved Debit/Credit") or
            (GLAcc."Gen. Posting Type" <> GLAcc."Last Approved Gen. Posting Type") or
            (GLAcc."Account Category" <> GLAcc."Last Approved Account Category") or
            (GLAcc."Account Subcategory" <> GLAcc."Last Approved Account Subcategory")
        );
    end;
}
