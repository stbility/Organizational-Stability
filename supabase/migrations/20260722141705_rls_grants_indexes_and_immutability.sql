create function private.is_platform_admin() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.theossindex_users u where u.id=(select auth.uid()) and u.platform_admin) $$;
create function private.is_org_member(target uuid) returns boolean language sql stable security definer set search_path='' as $$ select (select auth.uid()) is not null and exists(select 1 from public.org_memberships m where m.organization_id=target and m.user_id=(select auth.uid()) and m.active) $$;
create function private.is_org_admin(target uuid) returns boolean language sql stable security definer set search_path='' as $$ select (select auth.uid()) is not null and exists(select 1 from public.org_memberships m where m.organization_id=target and m.user_id=(select auth.uid()) and m.active and m.role in ('owner','admin')) $$;
create function private.can_access_org(target uuid) returns boolean language sql stable security definer set search_path='' as $$ select private.is_org_member(target) or exists(select 1 from public.consultant_clients c where c.client_organization_id=target and c.active and private.is_org_member(c.consultant_organization_id)) $$;
revoke all on function private.is_platform_admin(),private.is_org_member(uuid),private.is_org_admin(uuid),private.can_access_org(uuid) from public,anon;
grant execute on function private.is_platform_admin(),private.is_org_member(uuid),private.is_org_admin(uuid),private.can_access_org(uuid) to authenticated,service_role;

do $$ declare t text; begin foreach t in array array[
'canonical_indicators','theossindex_organizations','theossindex_users','org_memberships','user_consents','product_catalog','org_entitlements','org_stripe_customers','org_stripe_subscriptions','org_stripe_events',
'theossindex_assessment_sessions','theossindex_responses','theossindex_assessments','theossindex_scores','theossindex_history','theossindex_alerts','nt_entries','theossindex_reports','email_deliveries','resend_events',
'org_teams','org_team_members','consultant_clients','consultant_usage','certification_applications','certification_progress','theossindex_certifications','theossindex_benchmarks','enterprise_api_credentials','platform_jobs','theossindex_audit'
] loop execute format('alter table public.%I enable row level security',t); end loop; end $$;

create policy canonical_read on public.canonical_indicators for select to anon,authenticated using(true);
create policy product_read on public.product_catalog for select to anon,authenticated using(active);
create policy profile_read on public.theossindex_users for select to authenticated using(id=(select auth.uid()) or private.is_org_member(primary_organization_id) or private.is_platform_admin());
create policy profile_update on public.theossindex_users for update to authenticated using(id=(select auth.uid())) with check(id=(select auth.uid()) and platform_admin=(select u.platform_admin from public.theossindex_users u where u.id=(select auth.uid())));
create policy org_read on public.theossindex_organizations for select to authenticated using(private.can_access_org(id) or private.is_platform_admin());
create policy org_update on public.theossindex_organizations for update to authenticated using(private.is_org_admin(id) or private.is_platform_admin()) with check(private.is_org_admin(id) or private.is_platform_admin());
create policy membership_read on public.org_memberships for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy membership_write on public.org_memberships for all to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin()) with check(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy consent_own on public.user_consents for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy entitlement_read on public.org_entitlements for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy customer_read on public.org_stripe_customers for select to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy subscription_read on public.org_stripe_subscriptions for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy assessment_session_read on public.theossindex_assessment_sessions for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy assessment_session_insert on public.theossindex_assessment_sessions for insert to authenticated with check(private.is_org_member(organization_id) and created_by=(select auth.uid()));
create policy assessment_session_update on public.theossindex_assessment_sessions for update to authenticated using(created_by=(select auth.uid()) and status='draft') with check(created_by=(select auth.uid()));
create policy response_read on public.theossindex_responses for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy response_insert on public.theossindex_responses for insert to authenticated with check(private.is_org_member(organization_id) and created_by=(select auth.uid()));
create policy response_update on public.theossindex_responses for update to authenticated using(created_by=(select auth.uid())) with check(created_by=(select auth.uid()));
create policy assessment_read on public.theossindex_assessments for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy score_read on public.theossindex_scores for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy history_read on public.theossindex_history for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy alert_read on public.theossindex_alerts for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy alert_ack on public.theossindex_alerts for update to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin()) with check(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy narrative_read on public.nt_entries for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy report_read on public.theossindex_reports for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy delivery_read on public.email_deliveries for select to authenticated using(user_id=(select auth.uid()) or (organization_id is not null and private.is_org_admin(organization_id)) or private.is_platform_admin());
create policy team_read on public.org_teams for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy team_write on public.org_teams for all to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin()) with check(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy team_member_read on public.org_team_members for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy team_member_write on public.org_team_members for all to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin()) with check(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy consultant_client_read on public.consultant_clients for select to authenticated using(private.is_org_member(consultant_organization_id) or private.is_org_member(client_organization_id) or private.is_platform_admin());
create policy consultant_client_write on public.consultant_clients for all to authenticated using(private.is_org_admin(consultant_organization_id) or private.is_platform_admin()) with check(private.is_org_admin(consultant_organization_id) or private.is_platform_admin());
create policy consultant_usage_read on public.consultant_usage for select to authenticated using(private.is_org_member(organization_id) or private.is_platform_admin());
create policy application_read on public.certification_applications for select to authenticated using(applicant_id=(select auth.uid()) or private.is_org_admin(organization_id) or private.is_platform_admin());
create policy application_insert on public.certification_applications for insert to authenticated with check(applicant_id=(select auth.uid()) and private.is_org_member(organization_id));
create policy application_admin_update on public.certification_applications for update to authenticated using(private.is_platform_admin()) with check(private.is_platform_admin());
create policy progress_read on public.certification_progress for select to authenticated using(exists(select 1 from public.certification_applications a where a.id=application_id and (a.applicant_id=(select auth.uid()) or private.is_platform_admin())));
create policy certification_read on public.theossindex_certifications for select to authenticated using(private.can_access_org(organization_id) or private.is_platform_admin());
create policy benchmark_public_read on public.theossindex_benchmarks for select to anon,authenticated using(status='completed' and published_at is not null);
create policy credential_admin on public.enterprise_api_credentials for select to authenticated using(private.is_org_admin(organization_id) or private.is_platform_admin());
create policy jobs_admin_read on public.platform_jobs for select to authenticated using(private.is_platform_admin());
create policy audit_read on public.theossindex_audit for select to authenticated using((organization_id is not null and private.is_org_admin(organization_id)) or private.is_platform_admin());

revoke all on all tables in schema public from anon,authenticated;
grant select on public.canonical_indicators,public.product_catalog,public.theossindex_benchmarks to anon;
grant select on public.canonical_indicators,public.product_catalog,public.theossindex_organizations,public.theossindex_users,public.org_memberships,public.user_consents,public.org_entitlements,public.org_stripe_customers,public.org_stripe_subscriptions,public.theossindex_assessment_sessions,public.theossindex_responses,public.theossindex_assessments,public.theossindex_scores,public.theossindex_history,public.theossindex_alerts,public.nt_entries,public.theossindex_reports,public.email_deliveries,public.org_teams,public.org_team_members,public.consultant_clients,public.consultant_usage,public.certification_applications,public.certification_progress,public.theossindex_certifications,public.theossindex_benchmarks,public.enterprise_api_credentials,public.platform_jobs,public.theossindex_audit to authenticated;
grant insert,update on public.user_consents,public.theossindex_assessment_sessions,public.theossindex_responses,public.theossindex_alerts,public.org_teams,public.org_team_members,public.consultant_clients,public.certification_applications to authenticated;
grant delete on public.org_teams,public.org_team_members,public.consultant_clients to authenticated;
grant select,insert,update,delete on all tables in schema public to service_role;

create index memberships_user_org_idx on public.org_memberships(user_id,organization_id) where active;
create index entitlements_org_status_idx on public.org_entitlements(organization_id,entitlement_status,ends_at);
create index responses_session_idx on public.theossindex_responses(session_id);
create index assessments_org_created_idx on public.theossindex_assessments(organization_id,created_at desc);
create index scores_org_created_idx on public.theossindex_scores(organization_id,created_at desc);
create index history_org_created_idx on public.theossindex_history(organization_id,created_at desc);
create index alerts_org_created_idx on public.theossindex_alerts(organization_id,created_at desc);
create index reports_org_created_idx on public.theossindex_reports(organization_id,created_at desc);
create index jobs_available_idx on public.platform_jobs(job_status,available_at) where job_status in('pending','failed');
create index audit_org_created_idx on public.theossindex_audit(organization_id,created_at desc);

create function private.reject_mutation() returns trigger language plpgsql security invoker set search_path='' as $$ begin raise exception 'immutable canonical history cannot be updated or deleted'; end $$;
revoke all on function private.reject_mutation() from public,anon,authenticated;
create trigger canonical_indicators_immutable before update or delete on public.canonical_indicators for each row execute function private.reject_mutation();
create trigger scores_immutable before update or delete on public.theossindex_scores for each row execute function private.reject_mutation();
create trigger history_immutable before update or delete on public.theossindex_history for each row execute function private.reject_mutation();
create trigger audit_immutable before update or delete on public.theossindex_audit for each row execute function private.reject_mutation();

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('theossindex-reports','theossindex-reports',false,10485760,array['application/pdf']) on conflict(id) do nothing;
