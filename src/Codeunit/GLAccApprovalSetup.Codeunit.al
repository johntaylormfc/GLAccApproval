codeunit 50210 "G/L Account Approval Setup"
{
    // ============================================================
    // G/L Account Approval Setup
    //
    // Installs the G/L Account Approval workflow template and
    // registers workflow events/responses on app installation.
    // ============================================================

    Permissions = tabledata "G/L Account" = rimd,
                  tabledata "Workflow Event" = rimd,
                  tabledata "Workflow Response" = rimd,
                  tabledata "Workflow Step" = rimd,
                  tabledata "Workflow Step Argument" = rimd,
                  tabledata "Approval Workflow Setup" = rimd;

    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        RegisterWorkflowEvents();
        RegisterWorkflowResponses();
        CreateWorkflowTemplate();
        EnableApprovalWorkflowSetup();
    end;

    local procedure RegisterWorkflowEvents()
    var
        WorkflowEvent: Record "Workflow Event";
        WorkflowCodeunit: Record "Workflow Codeunit";
        EventInstream: InStream;
        StepInstream: InStream;
        EventsXML: Label '''
            <Events>
                <Event code="50100" name="G/L Account - Approval Requested" description="When a G/L Account is submitted for approval." table="G/L Account"/>
                <Event code="50101" name="G/L Account - Approval Cancelled" description="When a G/L Account approval request is cancelled." table="G/L Account"/>
                <Event code="50102" name="G/L Account - Approval Approved" description="When a G/L Account is approved." table="G/L Account"/>
                <Event code="50103" name="G/L Account - Approval Rejected" description="When a G/L Account approval request is rejected." table="G/L Account"/>
                <Event code="50104" name="G/L Account - Approval Delegated" description="When a G/L Account approval request is delegated." table="G/L Account"/>
            </Events>''';
    begin
        // Register the workflow codeunit
        if not WorkflowCodeunit.Get(CODEUNIT::"G/L Account Approval WFlow Event") then begin
            WorkflowCodeunit.Init();
            WorkflowCodeunit."Codeunit ID" := CODEUNIT::"G/L Account Approval WFlow Event";
            WorkflowCodeunit.Name := 'G/L Account Approval Workflow Events';
            WorkflowCodeunit.Insert();
        end;
    end;

    local procedure RegisterWorkflowResponses()
    var
        WorkflowResponse: Record "Workflow Response";
        WorkflowCodeunit: Record "Workflow Codeunit";
    begin
        // Register the workflow responses
        if not WorkflowCodeunit.Get(CODEUNIT::"G/L Account Approval WFlow Event") then begin
            WorkflowCodeunit.Init();
            WorkflowCodeunit."Codeunit ID" := CODEUNIT::"G/L Account Approval WFlow Event";
            WorkflowCodeunit.Name := 'G/L Account Approval Workflow Events';
            WorkflowCodeunit.Insert();
        end;
    end;

    local procedure CreateWorkflowTemplate()
    var
        ApprovalWorkflowSetup: Record "Approval Workflow Setup";
    begin
        // Register G/L Account in the approval workflow setup
        if not ApprovalWorkflowSetup.Get(DATABASE::"G/L Account") then begin
            ApprovalWorkflowSetup.Init();
            ApprovalWorkflowSetup."Table ID" := DATABASE::"G/L Account";
            ApprovalWorkflowSetup."Approval Workflow" := true;
            ApprovalWorkflowSetup.Insert();
        end;
    end;

    local procedure EnableApprovalWorkflowSetup()
    var
        ApprovalWorkflowSetup: Record "Approval Workflow Setup";
    begin
        if ApprovalWorkflowSetup.Get(DATABASE::"G/L Account") then begin
            if not ApprovalWorkflowSetup."Approval Workflow" then begin
                ApprovalWorkflowSetup."Approval Workflow" := true;
                ApprovalWorkflowSetup.Modify();
            end;
        end;
    end;
}
