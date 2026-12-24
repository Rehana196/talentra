-- ============================================================================
-- Talentra Database (PostgreSQL 19)
-- 10_notifications_community.sql  (Phase 4: Notifications, Preferences, Community)
-- Note: notification_delivery is range-partitioned by queued_at.
-- ============================================================================

CREATE TABLE notifications.user_notification_preference (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    channel_type_id     bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    event_category_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_enabled          boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_user_notif_pref_combo UNIQUE (app_user_id, channel_type_id, event_category_id)
);

CREATE TABLE notifications.job_alert_preference (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    candidate_profile_id    bigint       NOT NULL REFERENCES profile.candidate_profile(id) ON UPDATE CASCADE ON DELETE CASCADE,
    alert_name              varchar(120) NOT NULL,
    keywords                varchar(300),
    city_id                 bigint       REFERENCES master_data.city(id) ON UPDATE CASCADE ON DELETE SET NULL,
    job_category_id         bigint       REFERENCES master_data.job_category(id) ON UPDATE CASCADE ON DELETE SET NULL,
    frequency_id            bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    is_active               boolean      NOT NULL DEFAULT true,
    last_sent_at            timestamptz,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint
);

CREATE TABLE notifications.user_privacy_setting (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id             bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    profile_visibility_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    show_salary_expectation boolean      NOT NULL DEFAULT false,
    allow_recruiter_outreach boolean     NOT NULL DEFAULT true,
    allow_consultant_view   boolean      NOT NULL DEFAULT true,
    created_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              bigint,
    updated_at              timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              bigint,
    CONSTRAINT uq_user_privacy_setting_user UNIQUE (app_user_id)
);

CREATE TABLE notifications.notification (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    recipient_user_id   bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    event_category_id   bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    title_label_key     varchar(150) NOT NULL,
    payload_json        jsonb        NOT NULL DEFAULT '{}'::jsonb,
    is_read             boolean      NOT NULL DEFAULT false,
    read_at             timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint
);
COMMENT ON TABLE notifications.notification IS 'Logical notification record. Message bodies are NOT stored long-term per Section 6 integration boundary.';

-- Partitioned high-volume delivery log (Milestone 18 B57)
CREATE TABLE notifications.notification_delivery (
    id                      bigint GENERATED ALWAYS AS IDENTITY,
    notification_id         bigint       NOT NULL REFERENCES notifications.notification(id) ON UPDATE CASCADE ON DELETE CASCADE,
    channel_type_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    provider_name           varchar(80)  NOT NULL,
    external_message_ref    varchar(150),
    delivery_status_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    error_code              varchar(60),
    attempt_count           smallint     NOT NULL DEFAULT 1,
    queued_at               timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sent_at                 timestamptz,
    delivered_at            timestamptz,
    PRIMARY KEY (id, queued_at),
    CONSTRAINT chk_notif_delivery_attempts CHECK (attempt_count > 0)
) PARTITION BY RANGE (queued_at);

CREATE TABLE notifications.notification_delivery_p_2026_10 PARTITION OF notifications.notification_delivery
    FOR VALUES FROM ('2026-10-01 00:00:00+00') TO ('2026-11-01 00:00:00+00');
CREATE TABLE notifications.notification_delivery_p_2026_11 PARTITION OF notifications.notification_delivery
    FOR VALUES FROM ('2026-11-01 00:00:00+00') TO ('2026-12-01 00:00:00+00');
CREATE TABLE notifications.notification_delivery_p_2026_12 PARTITION OF notifications.notification_delivery
    FOR VALUES FROM ('2026-12-01 00:00:00+00') TO ('2027-01-01 00:00:00+00');
CREATE TABLE notifications.notification_delivery_p_2027_01 PARTITION OF notifications.notification_delivery
    FOR VALUES FROM ('2027-01-01 00:00:00+00') TO ('2027-02-01 00:00:00+00');
CREATE TABLE notifications.notification_delivery_p_default PARTITION OF notifications.notification_delivery DEFAULT;
COMMENT ON TABLE notifications.notification_delivery IS 'High-volume write path partitioned monthly by queued_at. Stores delivery status & provider ref only.';

CREATE TABLE notifications.community_post (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    author_user_id      bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    language_id         bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    post_title          varchar(200) NOT NULL,
    post_body           text         NOT NULL,
    post_status_id      bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reaction_count      integer      NOT NULL DEFAULT 0,
    deleted_at          timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT chk_community_post_reactions CHECK (reaction_count >= 0)
);
COMMENT ON COLUMN notifications.community_post.post_body IS 'Sensitivity: Public | Unbounded text justified for user-authored forum posts';

CREATE TABLE notifications.community_reaction (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    community_post_id   bigint       NOT NULL REFERENCES notifications.community_post(id) ON UPDATE CASCADE ON DELETE CASCADE,
    app_user_id         bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE CASCADE,
    reaction_type_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_community_reaction_user_post UNIQUE (community_post_id, app_user_id)
);

CREATE TABLE notifications.support_ticket (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reporter_user_id    bigint       NOT NULL REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    assigned_to_user_id bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    ticket_number       varchar(40)  NOT NULL,
    category_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    priority_id         bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    ticket_status_id    bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    subject_text        varchar(200) NOT NULL,
    description_text    text         NOT NULL,
    language_id         bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    resolved_at         timestamptz,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_support_ticket_number UNIQUE (ticket_number)
);
COMMENT ON COLUMN notifications.support_ticket.description_text IS 'Sensitivity: Personal | May contain user issue context; unbounded justified';

CREATE TABLE notifications.faq (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    faq_code            varchar(60)  NOT NULL,
    category_name       varchar(100) NOT NULL,
    language_id         bigint       NOT NULL REFERENCES master_data.language(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    question_text       varchar(500) NOT NULL,
    answer_text         text         NOT NULL,
    sort_order          integer      NOT NULL DEFAULT 1,
    is_published        boolean      NOT NULL DEFAULT true,
    created_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by          bigint,
    updated_at          timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by          bigint,
    CONSTRAINT uq_faq_code_lang UNIQUE (faq_code, language_id)
);

CREATE TABLE notifications.referral_event (
    id                      bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    referral_tracking_id    bigint       NOT NULL REFERENCES profile.referral_tracking(id) ON UPDATE CASCADE ON DELETE CASCADE,
    event_type_id           bigint       NOT NULL REFERENCES master_data.enum_value(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    reward_credits          numeric(10,2) NOT NULL DEFAULT 0.00,
    occurred_at             timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_referral_event_credits CHECK (reward_credits >= 0)
);

CREATE TABLE notifications.social_share_event (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    app_user_id         bigint       REFERENCES admin_security.app_user(id) ON UPDATE CASCADE ON DELETE SET NULL,
    job_requirement_id  bigint       REFERENCES recruitment.job_requirement(id) ON UPDATE CASCADE ON DELETE SET NULL,
    platform_name       varchar(60)  NOT NULL,
    outbound_url        varchar(500) NOT NULL,
    shared_at           timestamptz  NOT NULL DEFAULT CURRENT_TIMESTAMP
);
COMMENT ON TABLE notifications.social_share_event IS 'Social sharing boundary: outbound links & events only, never stores external post content.';
