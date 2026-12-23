"use client";

import { useState } from "react";
import { StatusTimeline, type TimelineStep } from "@/components/healthcare/status-timeline";
import { Alert } from "@/components/ui/alert";
import { Badge } from "@/components/ui/badge";
import { ButtonLink } from "@/components/ui/button";
import { Card, CardHeader } from "@/components/ui/card";
import { DataTable, type DataColumn } from "@/components/ui/data-table";
import { auditActionLabel } from "@/features/admin/permissions";
import { ActivityList, ActivityRow, DescriptionList } from "@/components/ui/lists";
import { MetricCard, MetricGrid } from "@/components/ui/metric-card";
import { Pagination } from "@/components/ui/pagination";
import { StateMessage } from "@/components/ui/state-message";
import { ErrorRow, LoadingRows } from "@/features/workspace/states";
import { OperationsPageHeading, formatOperationsDateTime } from "@/features/workspace/record-layout";
import { NotificationPreferencesPanel } from "@/features/workspace/notification-preferences";
import { useResource } from "@/features/workspace/use-resource";
import { usePageFor } from "@/features/workspace/paging";
import { labApi, type LabAuditEvent } from "./lab-api";
import { useLaboratory } from "./laboratory-workspace";
import { OrderQueue } from "./orders";
import { countRequests, labReference, labResultReview } from "./status";

const EYEBROW = "Laboratory partner";

/** The stages MedNet supports today, in order (Figma "Processing stages" reduced to real states). */
const SUPPORTED_STAGES: TimelineStep[] = [
  { id: "assigned", title: "Assigned by MedNet", state: "complete", stateLabel: "Administrator", detail: "Request assigned to your account" },
  { id: "processing", title: "Processing started", state: "current", stateLabel: "Laboratory", detail: "You start the order" },
  { id: "result", title: "Result submitted", state: "pending", stateLabel: "Laboratory", detail: "Sent for doctor review, not to the patient" },
  { id: "review", title: "Doctor review", state: "required", stateLabel: "Doctor", detail: "Release or return" },
  { id: "released", title: "Released to patient", state: "locked", stateLabel: "Doctor", detail: "Order closes" },
];

export function LaboratoryOverview() {
  const { requests, reloadRequests } = useLaboratory();
  return (
    <>
      <OperationsPageHeading
        eyebrow={EYEBROW}
        title="Order operations"
        description="Review assigned orders, process them and submit results for doctor review."
        action={
          <ButtonLink href="/laboratory/orders" variant="secondary">
            All orders
          </ButtonLink>
        }
      />
      {requests.state === "loading" ? (
        <LoadingRows label="Loading your order counts" rows={2} />
      ) : requests.state === "error" ? (
        <ErrorRow title="Your order counts could not be loaded" status={requests.status} onRetry={reloadRequests} />
      ) : (
        <Counts />
      )}
      <OrderQueue limit={5} defaultStatus="" />
      <Card>
        <CardHeader
          eyebrow="Specimen and result workflow"
          title="Processing stages"
          action={
            <ButtonLink href="/laboratory/specimens" variant="secondary" size="sm">
              Specimen steps
            </ButtonLink>
          }
        />
        <div className="mt-5">
          <StatusTimeline orientation="horizontal" label="Supported processing stages" steps={SUPPORTED_STAGES} />
        </div>
        <Alert tone="warning" title="Submitting does not release a result." className="mt-5">
          A submitted result stays private until a doctor caring for the patient reviews and releases it. Specimen receipt,
          custody and laboratory-side validation steps are not available in MedNet yet.
        </Alert>
      </Card>
    </>
  );
}

function Counts() {
  const { requests } = useLaboratory();
  const counts = countRequests(requests.state === "ready" ? requests.data : []);
  return (
    <MetricGrid>
      <MetricCard tone="warning" value={counts.notStarted} label="Not started" hint="Assigned, waiting for you" />
      <MetricCard tone="info" value={counts.processing} label="Processing" hint="Result to submit or under doctor review" />
      <MetricCard tone="success" value={counts.released} label="Released" hint="Result released by a doctor" />
      <MetricCard tone="neutral" value={counts.cancelled} label="Cancelled" hint={`${counts.total} assigned in total`} />
    </MetricGrid>
  );
}

export function LaboratoryOrders() {
  return (
    <>
      <OperationsPageHeading
        eyebrow={EYEBROW}
        title="Orders"
        description="Every laboratory request assigned to your account. Start processing, then submit the result for doctor review."
      />
      <OrderQueue />
    </>
  );
}

const RESULT_GROUPS: Array<{ status: string; title: string; empty: string }> = [
  { status: "RETURNED", title: "Returned by a doctor", empty: "No returned results." },
  { status: "PENDING_REVIEW", title: "Awaiting doctor review", empty: "No results are awaiting review." },
  { status: "RELEASED", title: "Released to the patient", empty: "No results have been released yet." },
];

/** Results per page in each review-status group. */
export const RESULTS_PAGE_SIZE = 10;

/**
 * Results: the laboratory's own submissions with the doctor's review outcome, one paged list per review
 * status (`GET /partner/lab-results?status=&page=`, Phase 5D; before, the newest 100 overall). Read-only;
 * the laboratory never releases a result.
 */
export function LaboratoryResults() {
  return (
    <>
      <OperationsPageHeading
        eyebrow={EYEBROW}
        title="Results"
        description="Results you submitted and what the reviewing doctor decided. Patients see a result only after a doctor releases it."
      />
      <div className="grid items-start gap-6 xl:grid-cols-3">
        {RESULT_GROUPS.map((group) => (
          <ResultGroup key={group.status} {...group} />
        ))}
      </div>
      <p className="text-caption text-text-secondary">
        A returned result stays with you: open the order to submit a correction. Only the reviewing doctor can release or return a result.
      </p>
    </>
  );
}

function ResultGroup({ status, title, empty }: { status: string; title: string; empty: string }) {
  const { requests } = useLaboratory();
  const [page, setPage] = useState(0);
  const { resource, reload } = useResource((signal) => labApi.resultsPage(status, page, RESULTS_PAGE_SIZE, signal), `${status}-${page}`);
  const tests = new Map((requests.state === "ready" ? requests.data : []).map((request) => [request.id, request.requestedService]));
  const review = labResultReview(status);
  return (
    <Card>
      <CardHeader
        eyebrow="Result workflow"
        title={title}
        action={resource.state === "ready" ? <Badge tone={review.tone}>{`${resource.data.totalElements}`}</Badge> : undefined}
      />
      <div className="mt-4 flex flex-col gap-4">
        {resource.state === "loading" ? (
          <LoadingRows label={`Loading: ${title}`} rows={2} />
        ) : resource.state === "error" ? (
          <ErrorRow title={`${title} could not be loaded`} status={resource.status} onRetry={reload} />
        ) : resource.data.content.length ? (
          <ActivityList label={title}>
            {resource.data.content.map((result) => (
              <ActivityRow
                key={result.id}
                marker="LAB"
                tileTone={status === "RELEASED" ? "success" : status === "RETURNED" ? "warning" : "info"}
                title={`${labReference(result.requestId)} · ${tests.get(result.requestId) ?? "Laboratory request"}`}
                meta={
                  status === "PENDING_REVIEW"
                    ? `Submitted ${formatOperationsDateTime(result.createdAt)}`
                    : `Submitted ${formatOperationsDateTime(result.createdAt)} · ${status === "RETURNED" ? "returned" : "released"} ${formatOperationsDateTime(result.reviewedAt ?? result.createdAt)}`
                }
                href={status === "RETURNED" ? "/laboratory/orders" : undefined}
              />
            ))}
          </ActivityList>
        ) : (
          <StateMessage kind="empty" layout="inline" title={empty} />
        )}
        {resource.state === "ready" ? (
          <Pagination
            page={resource.data.number + 1}
            totalPages={resource.data.totalPages}
            onPageChange={(next) => setPage(next - 1)}
            label={`${title}: pages`}
          />
        ) : null}
      </div>
    </Card>
  );
}

export function LaboratoryProfile() {
  const { session } = useLaboratory();
  return (
    <>
      <OperationsPageHeading eyebrow={EYEBROW} title="Your account" description="The account MedNet assigns laboratory requests to." />
      <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1fr)_22rem]">
        <Card>
          <CardHeader eyebrow="Account" title="Sign-in" titleAs="h3" />
          <DescriptionList
            className="mt-4"
            items={[
              { term: "Email", detail: session.email },
              { term: "Account type", detail: "Laboratory partner" },
              { term: "Organization", detail: "Not recorded in MedNet (accounts are individual)" },
            ]}
          />
          <p className="mt-4 text-caption text-text-secondary">Name, email and password changes go through a MedNet administrator.</p>
        </Card>
        <NotificationPreferencesPanel />
        <Card>
          <CardHeader eyebrow="Permissions" title="What this account can do" titleAs="h3" />
          <ul className="mt-4 flex list-disc flex-col gap-2 pl-5 text-data text-ink-soft">
            <li>See laboratory requests assigned to this account.</li>
            <li>Start processing an assigned request.</li>
            <li>Submit a result for doctor review, and a corrected result if one is returned.</li>
            <li>It cannot release results, see patient identity or records, or change other requests.</li>
          </ul>
        </Card>
      </div>
    </>
  );
}

/* ---------- Presentation-only views (no backend; DESIGN_SYSTEM.md §11) ---------- */

function PresentationFrame({
  title,
  description,
  unavailable,
  notice,
}: {
  title: string;
  description: string;
  unavailable: string;
  notice: string;
}) {
  return (
    <>
      <OperationsPageHeading eyebrow={EYEBROW} title={title} description={description} />
      <Alert tone="info" title={unavailable}>
        {notice}
      </Alert>
    </>
  );
}

export function LaboratorySpecimens() {
  return (
    <PresentationFrame
      title="Specimens"
      unavailable="Specimen tracking is not available in MedNet yet"
      description="Use Orders to process laboratory requests assigned to your account."
      notice="No specimen lifecycle or receipt checks are recorded in MedNet yet."
    />
  );
}

export function LaboratoryCatalogue() {
  return (
    <PresentationFrame
      title="Test catalogue"
      unavailable="A test catalogue is not available in MedNet yet"
      description="Patients enter their requested test in their own words."
      notice="MedNet has no test catalogue. Patients describe the test they need in their own words, and that text is what you see on each order."
    />
  );
}

export function LaboratoryPricing() {
  return (
    <PresentationFrame
      title="Pricing and payouts"
      unavailable="Pricing and payouts are not available on MedNet"
      description="Payment collection and laboratory payouts are not supported."
      notice="No balances, prices, or payout details are recorded in MedNet."
    />
  );
}

export function LaboratoryAudit() {
  const [size, setSize] = useState(10);
  const [page, setPage] = usePageFor(String(size));
  const { resource, reload } = useResource((signal) => labApi.auditPage(page, size, signal), `${page}-${size}`);
  const columns: DataColumn<LabAuditEvent>[] = [
    { id: "when", header: "When (Liberia time)", cell: (event) => <time dateTime={event.createdAt}>{formatOperationsDateTime(event.createdAt)}</time> },
    { id: "action", header: "Action", primary: true, cell: (event) => auditActionLabel(event.action) },
    { id: "record", header: "Record", cell: (event) => `${event.resourceType.replaceAll("_", " ")} ${event.resourceId.slice(0, 8).toUpperCase()}` },
  ];

  return (
    <>
      <OperationsPageHeading eyebrow={EYEBROW} title="Audit history" description="What this laboratory account has done in MedNet, newest first." />
      <Card className="flex flex-col gap-5">
        <CardHeader eyebrow="Your actions" title="Recorded events" />
        {resource.state === "loading" ? (
          <LoadingRows label="Loading your history" />
        ) : resource.state === "error" ? (
          <ErrorRow title="Your history could not be loaded" status={resource.status} onRetry={reload} />
        ) : resource.data.content.length === 0 ? (
          <StateMessage kind="empty" title="No actions recorded yet" />
        ) : (
          <>
            <DataTable caption="Recorded events" columns={columns} rows={resource.data.content} rowKey={(event) => event.id} />
            <Pagination page={resource.data.number + 1} totalPages={resource.data.totalPages} onPageChange={(next) => setPage(next - 1)} label="Audit history pages" pageSize={size} onPageSizeChange={setSize} totalItems={resource.data.totalElements} />
          </>
        )}
      </Card>
    </>
  );
}
