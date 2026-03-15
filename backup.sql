--
-- PostgreSQL database dump
--

\restrict L8D4huQOuLBRdSXZLWiG72QbEfevKESWpFRlkeanvuviWBhISS5S1tLVazcwaMj

-- Dumped from database version 18.0
-- Dumped by pg_dump version 18.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: call_logs; Type: TABLE; Schema: public; Owner: myuser
--

CREATE TABLE public.call_logs (
    id integer NOT NULL,
    call_sid character varying(128),
    caller_number character varying(64),
    language character varying(10) DEFAULT 'en'::character varying,
    selected_faq_id integer,
    captured_question_original text,
    captured_question_english text,
    recording_url text,
    status character varying(30) DEFAULT 'pending'::character varying,
    created_at timestamp without time zone DEFAULT now(),
    ended_at timestamp without time zone,
    answer_text text,
    admin_reply text
);


ALTER TABLE public.call_logs OWNER TO myuser;

--
-- Name: call_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: myuser
--

CREATE SEQUENCE public.call_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.call_logs_id_seq OWNER TO myuser;

--
-- Name: call_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: myuser
--

ALTER SEQUENCE public.call_logs_id_seq OWNED BY public.call_logs.id;


--
-- Name: faqs; Type: TABLE; Schema: public; Owner: myuser
--

CREATE TABLE public.faqs (
    id integer NOT NULL,
    key_num integer,
    question text NOT NULL,
    answer text NOT NULL,
    answer_malayalam text,
    created_at timestamp without time zone DEFAULT now(),
    language character varying(5) DEFAULT 'en'::character varying,
    keywords text
);


ALTER TABLE public.faqs OWNER TO myuser;

--
-- Name: faqs_id_seq; Type: SEQUENCE; Schema: public; Owner: myuser
--

CREATE SEQUENCE public.faqs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.faqs_id_seq OWNER TO myuser;

--
-- Name: faqs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: myuser
--

ALTER SEQUENCE public.faqs_id_seq OWNED BY public.faqs.id;


--
-- Name: call_logs id; Type: DEFAULT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.call_logs ALTER COLUMN id SET DEFAULT nextval('public.call_logs_id_seq'::regclass);


--
-- Name: faqs id; Type: DEFAULT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.faqs ALTER COLUMN id SET DEFAULT nextval('public.faqs_id_seq'::regclass);


--
-- Data for Name: call_logs; Type: TABLE DATA; Schema: public; Owner: myuser
--

COPY public.call_logs (id, call_sid, caller_number, language, selected_faq_id, captured_question_original, captured_question_english, recording_url, status, created_at, ended_at, answer_text, admin_reply) FROM stdin;
53	SIM1767847329821	SIMULATOR	ml	7	\N	\N	\N	solved	2026-01-08 10:12:21.608611	2026-01-08 10:12:32.545056	ഞങ്ങൾ 5 ശാഖകളിലായി ബി.ടെക് കോഴ്‌സുകൾ നൽകുന്നു.	\N
55	SIM1768277659473	SIMULATOR	en	1	\N	\N	\N	solved	2026-01-13 09:44:33.136358	2026-01-13 09:44:34.063938	The college operates from 9 AM to 4 PM.	\N
56	SIM1768277680744	SIMULATOR	ml	7	\N	\N	\N	solved	2026-01-13 09:44:46.065283	2026-01-13 09:44:48.175612	ഞങ്ങൾ 5 ശാഖകളിലായി ബി.ടെക് കോഴ്‌സുകൾ നൽകുന്നു.	\N
57	SIM1768277692978	SIMULATOR	en	\N	what is the fee structure for 4 years	\N	\N	pending	2026-01-13 09:45:04.445639	\N	\N	\N
58	SIM1768450429232	SIMULATOR	en	1	\N	\N	\N	solved	2026-01-15 09:43:55.092495	2026-01-15 09:43:58.406491	The college operates from 9 AM to 4 PM.	\N
59	SIM1768450446261	SIMULATOR	ml	7	\N	\N	\N	solved	2026-01-15 09:44:18.095344	2026-01-15 09:44:21.508737	ഞങ്ങൾ 5 ശാഖകളിലായി ബി.ടെക് കോഴ്‌സുകൾ നൽകുന്നു.	\N
60	SIM1768450467084	SIMULATOR	en	\N	is the college NBA accredited	\N	\N	pending	2026-01-15 09:44:37.569073	\N	\N	\N
87	SIM1768495545884	\N	en	\N	What are the adquations procedure?	\N	\N	solved	2026-01-15 22:16:10.567101	2026-01-15 22:16:10.567101	Admissions are based on KEAM rank.	\N
30	SIM1767794706530	SIMULATOR	en	2	\N	\N	\N	solved	2026-01-07 19:37:14.208227	2026-01-07 19:37:20.369172	We offer B.Tech in 5 branches.	\N
33	SIM1767796998654	SIMULATOR	en	1	\N	\N	\N	solved	2026-01-07 20:17:15.139493	2026-01-07 20:17:15.707702	The college operates from 9 AM to 4 PM.	\N
34	SIM1767801894244	SIMULATOR	ml	6	\N	\N	\N	solved	2026-01-07 21:35:01.255829	2026-01-07 21:35:01.741261	കോളേജ് രാവിലെ 9 മണി മുതൽ വൈകിട്ട് 4 മണി വരെ പ്രവർത്തിക്കുന്നു.	\N
40	SIM1767804312370	SIMULATOR	en	\N	when will first years get ID card	\N	\N	pending	2026-01-07 22:15:22.061023	\N	\N	\N
66	SIM1768491324673	\N	en	\N	What are the admission procedures?	\N	\N	pending	2026-01-15 21:05:59.249198	\N	\N	\N
67	SIM1768491383491	\N	en	\N	What is the college timing?	\N	\N	pending	2026-01-15 21:06:52.920236	\N	\N	\N
68	SIM1768492005923	\N	en	\N	is hostel facility available	\N	\N	pending	2026-01-15 21:17:30.009968	\N	\N	\N
69	SIM1768492619814	\N	en	\N	East Hostel Facility Available	\N	\N	solved	2026-01-15 21:27:47.649016	2026-01-15 21:27:47.649016	Yes, separate hostel facilities are available for boys and girls.	\N
70	SIM1768492690360	\N	en	\N	What is the college timing?	\N	\N	pending	2026-01-15 21:28:42.673372	\N	\N	\N
42	SIM1767844676708	SIMULATOR	en	7	what is the fee structure for 4 years	\N	\N	solved	2026-01-08 09:28:03.625332	2026-01-08 09:29:22.999952	ഞങ്ങൾ 5 ശാഖകളിലായി ബി.ടെക് കോഴ്‌സുകൾ നൽകുന്നു.	\N
48	SIM1767844948971	SIMULATOR	en	\N	what is the fee structure for 4 years	\N	\N	pending	2026-01-08 09:32:40.591541	\N	\N	\N
49	SIM1767844995421	SIMULATOR	en	\N	is the college NBA accredited	\N	\N	pending	2026-01-08 09:33:56.810895	\N	\N	\N
71	SIM1768493950359	\N	en	\N	What are the attributions of Seizure?	\N	\N	pending	2026-01-15 21:49:51.996926	\N	\N	\N
72	SIM1768493999652	\N	en	\N	is their hostel facility.	\N	\N	pending	2026-01-15 21:50:30.262064	\N	\N	\N
50	SIM1767845039675	SIMULATOR	en	2	what is the fee structure for 4 years	\N	\N	pending	2026-01-08 10:11:36.350595	2026-01-08 10:11:46.419509	We offer B.Tech in 5 branches.	\N
73	SIM1768494037701	\N	en	\N	What is the college timing?	\N	\N	pending	2026-01-15 21:51:09.557491	\N	\N	\N
74	SIM1768494097700	\N	en	\N	Is there hostel facilities?	\N	\N	solved	2026-01-15 21:52:08.872736	2026-01-15 21:52:08.872736	Yes, separate hostel facilities are available for boys and girls.	\N
75	SIM1768494136207	\N	en	\N	These they are like the way facility.	\N	\N	solved	2026-01-15 21:52:46.444947	2026-01-15 21:52:46.444947	Yes, separate hostel facilities are available for boys and girls.	\N
76	SIM1768494320882	\N	en	\N	What is the co-plage timing?	\N	\N	solved	2026-01-15 21:55:53.238924	2026-01-15 21:58:22.083992	Admissions are based on KEAM rank.	\N
79	SIM1768494580784	\N	en	\N	It's thereby trustworthy person	\N	\N	pending	2026-01-15 22:00:22.083019	\N	\N	\N
80	SIM1768494639031	\N	en	\N	is their library facility.	\N	\N	solved	2026-01-15 22:01:02.404194	2026-01-15 22:01:02.404194	Yes, separate hostel facilities are available for boys and girls.	\N
81	SIM1768494718137	\N	en	\N	What is the college timing?	\N	\N	solved	2026-01-15 22:02:25.628311	2026-01-15 22:02:25.628311	The college operates from 9 AM to 4 PM.	\N
82	SIM1768494939649	\N	en	\N	Is there hostel facility?	\N	\N	solved	2026-01-15 22:06:11.885808	2026-01-15 22:06:11.885808	Yes, separate hostel facilities are available for boys and girls.	\N
83	SIM1768494980458	\N	en	\N	is there like the rest of the facility.	\N	\N	solved	2026-01-15 22:06:43.883736	2026-01-15 22:06:43.883736	Yes, separate hostel facilities are available for boys and girls.	\N
84	SIM1768495013071	\N	en	\N	is their library facility.	\N	\N	solved	2026-01-15 22:07:22.094573	2026-01-15 22:07:22.094573	Yes, separate hostel facilities are available for boys and girls.	\N
85	SIM1768495228989	\N	en	\N	Please, giant lights are there for safety.	\N	\N	pending	2026-01-15 22:11:07.444253	\N	\N	\N
86	SIM1768495468324	\N	en	\N	Peace there like the way facility.	\N	\N	solved	2026-01-15 22:14:53.247121	2026-01-15 22:14:53.247121	Yes, separate hostel facilities are available for boys and girls.	\N
123	SIM1768833001829	SIMULATOR	en	\N	is there library facility	\N	\N	solved	2026-01-19 20:00:35.35241	2026-01-19 20:00:35.35241	The college has a well-equipped central library.	\N
124	SIM1768833044679	SIMULATOR	en	\N	is there hostel facility	\N	\N	solved	2026-01-19 20:01:02.038975	2026-01-19 20:01:02.038975	Yes, separate hostel facilities are available for boys and girls.	\N
125	SIM1768833133206	SIMULATOR	en	\N	what are the admission procedures	\N	\N	solved	2026-01-19 20:02:34.070593	2026-01-19 20:02:34.070593	Admissions are based on KEAM rank.	\N
126	SIM1768833775751	SIMULATOR	en	\N	wha is the college timing	\N	\N	solved	2026-01-19 20:13:37.131313	2026-01-19 20:13:37.131313	The college operates from 9 AM to 4 PM.	\N
127	SIM1768833909379	SIMULATOR	ml	\N	college timing	\N	\N	solved	2026-01-19 20:15:20.775221	2026-01-19 20:15:37.190254	The college operates from 9 AM to 4 PM.	\N
129	SIM1768833945615	SIMULATOR	ml	\N	hostel facility	\N	\N	solved	2026-01-19 20:16:02.517505	2026-01-19 20:16:02.517505	Yes, separate hostel facilities are available for boys and girls.	\N
130	SIM1768834111999	SIMULATOR	en	\N	what is the fee structure for 4 years	\N	\N	pending	2026-01-19 20:18:38.929572	\N	\N	\N
131	SIM1768834129290	SIMULATOR	en	\N	library facility	\N	\N	solved	2026-01-19 20:19:11.242048	2026-01-19 20:19:11.242048	The college has a well-equipped central library.	\N
132	SIM1768834158517	\N	en	\N	is their host and facility.	\N	\N	solved	2026-01-19 20:20:38.929416	2026-01-19 20:20:38.929416	Yes, separate hostel facilities are available for boys and girls.	\N
133	SIM1768834789416	SIMULATOR	en	\N	admission procedures	\N	\N	solved	2026-01-19 20:30:10.499936	2026-01-19 20:30:10.499936	Admissions are based on KEAM rank.	\N
134	SIM1768834814974	SIMULATOR	ml	\N	ഹോസ്റ്റൽ സൗകര്യം	\N	\N	pending	2026-01-19 20:34:02.70005	\N	\N	\N
135	SIM1768835372634	SIMULATOR	ml	\N	ഹോസ്റ്റൽ സൗകര്യം	\N	\N	pending	2026-01-19 20:40:03.978539	\N	\N	\N
136	SIM1768835800118	SIMULATOR	en	\N	library facility	\N	\N	solved	2026-01-19 20:47:02.417998	2026-01-19 20:47:02.417998	The college has a well-equipped central library.	\N
137	SIM1768835833644	SIMULATOR	ml	\N	ഹോസ്റ്റൽ സൗകര്യം	\N	\N	solved	2026-01-19 20:47:46.055318	2026-01-19 20:47:46.055318	ആൺകുട്ടികൾക്കും പെൺകുട്ടികൾക്കും പ്രത്യേകം ഹോസ്റ്റൽ സൗകര്യം ലഭ്യമാണ്.	\N
138	SIM1768835884532	SIMULATOR	ml	\N	പ്രവേശന നടപടിക്രമം	\N	\N	solved	2026-01-19 20:48:31.004745	2026-01-19 20:48:31.004745	പ്രവേശനം KEAM റാങ്കിനെ അടിസ്ഥാനമാക്കിയുള്ളതാണ്.	\N
139	SIM1768835915303	SIMULATOR	ml	\N	ലൈബ്രറി സൗകര്യം	\N	\N	solved	2026-01-19 20:48:55.302688	2026-01-19 20:48:55.302688	കോളേജിൽ മികച്ച സൗകര്യമുള്ള കേന്ദ്ര ലൈബ്രറി ഉണ്ട്.	\N
140	SIM1768835978896	\N	en	\N	What is the admission procedure?	\N	\N	solved	2026-01-19 20:50:24.142777	2026-01-19 20:50:24.142777	Admissions are based on KEAM rank.	\N
142	SIM1769004161343	SIMULATOR	en	\N	admission procedure is on whaat basis	\N	\N	solved	2026-01-21 19:33:38.223207	2026-01-21 19:33:55.055703	Admissions are based on KEAM rank.	\N
146	SIM1769005280711	SIMULATOR	en	\N	college timing	\N	\N	solved	2026-01-21 19:51:32.854286	2026-01-21 19:51:44.909908	The college operates from 9 AM to 4 PM.	\N
150	SIM1769006599732	SIMULATOR	en	\N	admission procedures are based on what	\N	\N	solved	2026-01-21 20:13:38.778821	2026-01-21 20:13:38.778821	Admissions are based on KEAM rank.	\N
152	SIM1769007730945	SIMULATOR	en	\N	courses offered	\N	\N	solved	2026-01-21 20:32:29.170385	2026-01-21 20:32:29.170385	We offer B.Tech in Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering and MCA.	\N
154	SIM1769054906037	SIMULATOR	en	\N	courses offered	\N	\N	solved	2026-01-22 09:40:11.520494	2026-01-22 09:40:19.36131	We offer B.Tech in Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering and MCA.	\N
156	SIM1769055149440	SIMULATOR	ml	\N	കോഴ്‌സുകൾ	\N	\N	solved	2026-01-22 09:42:45.009414	2026-01-22 09:42:45.009414	കോളേജിൽ Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering ബി.ടെക് കോഴ്‌സുകൾ ലഭ്യമാണ്.	\N
157	SIM1769057433004	SIMULATOR	en	\N	Courses offered	\N	\N	solved	2026-01-22 10:40:05.475772	2026-01-22 10:40:07.401067	We offer B.Tech in Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering and MCA.	\N
159	SIM1769058666247	SIMULATOR	ml	\N	ഹോസ്റ്റൽ സൗകര്യം	\N	\N	solved	2026-01-22 10:41:18.949618	2026-01-22 10:41:18.949618	ആൺകുട്ടികൾക്കും പെൺകുട്ടികൾക്കും പ്രത്യേകം ഹോസ്റ്റൽ സൗകര്യം ലഭ്യമാണ്.	\N
160	SIM1769058689279	\N	en	\N	are vented for function.	\N	\N	pending	2026-01-22 10:42:43.09633	\N	\N	\N
161	SIM1769070137538	SIMULATOR	ml	\N	കോഴ്‌സുകൾ	\N	\N	solved	2026-01-22 13:52:42.181443	2026-01-22 13:52:42.181443	കോളേജിൽ Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering ബി.ടെക് കോഴ്‌സുകൾ ലഭ്യമാണ്.	\N
162	SIM1770907162687	SIMULATOR	en	\N	what is the fee structure for 4 years	\N	\N	pending	2026-02-12 20:09:36.193372	\N	\N	\N
163	SIM1770907195466	SIMULATOR	en	\N	courses offered	\N	\N	solved	2026-02-12 20:10:38.955331	2026-02-12 20:10:38.955331	We offer B.Tech in Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering and MCA.	\N
174	SIM1771000073504	9447596939	en	\N	who is the principal of the college	\N	\N	solved	2026-02-13 21:58:16.820117	2026-02-13 21:58:16.820117	The current principal of the college is Doctor Jaya V L	\N
208	SIM1771425420579	9447596939	en	\N	Who is the principal of the college?	\N	\N	solved	2026-02-18 20:07:20.744226	2026-02-18 20:07:20.744226	The current principal of the college is Doctor Jaya	\N
\.


--
-- Data for Name: faqs; Type: TABLE DATA; Schema: public; Owner: myuser
--

COPY public.faqs (id, key_num, question, answer, answer_malayalam, created_at, language, keywords) FROM stdin;
6	1	കോളേജ് സമയം	കോളേജ് രാവിലെ 9 മണി മുതൽ വൈകിട്ട് 4 മണി വരെ പ്രവർത്തിക്കുന്നു.	\N	2026-01-07 21:26:45.97425	ml	\N
9	3	ഹോസ്റ്റൽ സൗകര്യം	ആൺകുട്ടികൾക്കും പെൺകുട്ടികൾക്കും പ്രത്യേകം ഹോസ്റ്റൽ സൗകര്യം ലഭ്യമാണ്.	\N	2026-01-07 22:21:30.32387	ml	\N
11	4	പ്രവേശന നടപടിക്രമം	പ്രവേശനം KEAM റാങ്കിനെ അടിസ്ഥാനമാക്കിയുള്ളതാണ്.	\N	2026-01-07 22:22:47.044644	ml	\N
13	5	ലൈബ്രറി സൗകര്യം	കോളേജിൽ മികച്ച സൗകര്യമുള്ള കേന്ദ്ര ലൈബ്രറി ഉണ്ട്.	\N	2026-01-07 22:22:47.044644	ml	\N
8	3	Hostel facility	Yes, separate hostel facilities are available for boys and girls.	\N	2026-01-07 22:20:55.153737	en	hostel
12	5	Library facility	The college has a well-equipped central library.	\N	2026-01-07 22:22:47.044644	en	library
1	1	College timings	The college operates from 9 AM to 4 PM.	\N	2025-10-19 20:07:28.615832	en	college timings timing time
10	4	Admission procedure	Admissions are based on KEAM rank.	\N	2026-01-07 22:22:47.044644	en	admission procedure admission
14	6	Courses offered	We offer B.Tech in Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering and MCA.	\N	2026-01-21 20:03:57.493786	en	\N
15	6	കോഴ്‌സുകൾ	കോളേജിൽ Computer Science and Engineering, Artificial Intelligence & Data Science,  Electronics and Communication Engineering, Electrical and Electronics Engineering ബി.ടെക് കോഴ്‌സുകൾ ലഭ്യമാണ്.	\N	2026-01-21 20:03:57.493786	ml	\N
2	2	No. of branches	We offer B.Tech in 5 branches.	\N	2025-10-19 20:07:28.615832	en	\N
7	2	ശാഖകളുടെ എണ്ണം	ഞങ്ങൾ 5 ശാഖകളിലായി ബി.ടെക് കോഴ്‌സുകൾ നൽകുന്നു.	\N	2026-01-07 21:40:17.020796	ml	\N
16	\N	Who is the principal of the college?	The current principal of the college is Doctor Jaya V L	\N	2026-02-13 21:44:01.402151	en	\N
\.


--
-- Name: call_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: myuser
--

SELECT pg_catalog.setval('public.call_logs_id_seq', 208, true);


--
-- Name: faqs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: myuser
--

SELECT pg_catalog.setval('public.faqs_id_seq', 16, true);


--
-- Name: call_logs call_logs_call_sid_key; Type: CONSTRAINT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.call_logs
    ADD CONSTRAINT call_logs_call_sid_key UNIQUE (call_sid);


--
-- Name: call_logs call_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.call_logs
    ADD CONSTRAINT call_logs_pkey PRIMARY KEY (id);


--
-- Name: faqs faqs_pkey; Type: CONSTRAINT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.faqs
    ADD CONSTRAINT faqs_pkey PRIMARY KEY (id);


--
-- Name: call_logs call_logs_selected_faq_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: myuser
--

ALTER TABLE ONLY public.call_logs
    ADD CONSTRAINT call_logs_selected_faq_id_fkey FOREIGN KEY (selected_faq_id) REFERENCES public.faqs(id);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO myuser;


--
-- PostgreSQL database dump complete
--

\unrestrict L8D4huQOuLBRdSXZLWiG72QbEfevKESWpFRlkeanvuviWBhISS5S1tLVazcwaMj

