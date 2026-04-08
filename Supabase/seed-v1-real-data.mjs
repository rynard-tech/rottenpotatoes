#!/usr/bin/env node

const CURRENT_CONGRESS = 119;
const SELECTION = {
  senate: 24,
  house: 24
};

const SOURCE_URLS = {
  legislatorsCurrent:
    "https://raw.githubusercontent.com/unitedstates/congress-legislators/gh-pages/legislators-current.json",
  legislatorsSocial:
    "https://raw.githubusercontent.com/unitedstates/congress-legislators/gh-pages/legislators-social-media.json",
  voteviewMembers: "https://voteview.com/static/data/out/members/HSall_members.csv",
  senateVotes: `https://voteview.com/static/data/out/votes/S${CURRENT_CONGRESS}_votes.csv`,
  houseVotes: `https://voteview.com/static/data/out/votes/H${CURRENT_CONGRESS}_votes.csv`,
  senateRollcalls:
    `https://voteview.com/static/data/out/rollcalls/S${CURRENT_CONGRESS}_rollcalls.json`,
  houseRollcalls:
    `https://voteview.com/static/data/out/rollcalls/H${CURRENT_CONGRESS}_rollcalls.json`,
  senateContactXml: "https://www.senate.gov/general/contact_information/senators_cfm.xml",
  whiteHouseAdministration: "https://www.whitehouse.gov/administration/",
  whiteHouseCabinet: "https://www.whitehouse.gov/administration/cabinet/",
  whiteHouseCabinetNominees:
    "https://www.whitehouse.gov/presidential-actions/2025/01/cabinet-and-cabinet-level-nominations/",
  federalRegisterTrumpDocs:
    "https://www.federalregister.gov/api/v1/documents.json?conditions%5Bpresident%5D=donald-trump&conditions%5Btype%5D=PRESDOCU&order=newest&per_page=10"
};

const EXECUTIVE_ROSTER = [
  {
    slug: "donald-j-trump",
    name: "Donald J. Trump",
    role: "President of the United States",
    chamber: "executive",
    party: "republican",
    state: "FL",
    bio: "45th and 47th President of the United States.",
    sourceProfileURL: "https://www.whitehouse.gov/administration/president-donald-j-trump/",
    officialWebsiteURL: "https://www.whitehouse.gov/administration/president-donald-j-trump/",
    expertScore: 0.82,
    expertScoreConfidence: 0.45,
    officeAction: {
      type: "appointment",
      title: "Inaugurated as President of the United States",
      summary: "Donald J. Trump was sworn in as the 47th President of the United States.",
      vote: null,
      actionDate: "2025-01-20",
      ideologicalScore: 0.82,
      impactScore: 1,
      sourceURL: "https://www.whitehouse.gov/administration/president-donald-j-trump/",
      sourcePublisher: "The White House"
    }
  },
  {
    slug: "jd-vance",
    name: "J.D. Vance",
    role: "Vice President of the United States",
    chamber: "executive",
    party: "republican",
    state: "OH",
    bio: "Vice President of the United States and former U.S. Senator from Ohio.",
    sourceProfileURL: "https://www.whitehouse.gov/administration/vice-president-jd-vance/",
    officialWebsiteURL: "https://www.whitehouse.gov/administration/vice-president-jd-vance/",
    expertScore: 0.7,
    expertScoreConfidence: 0.45,
    officeAction: {
      type: "appointment",
      title: "Sworn in as Vice President of the United States",
      summary: "J.D. Vance was sworn in as Vice President alongside the President.",
      vote: null,
      actionDate: "2025-01-20",
      ideologicalScore: 0.7,
      impactScore: 0.88,
      sourceURL: "https://www.whitehouse.gov/administration/vice-president-jd-vance/",
      sourcePublisher: "The White House"
    }
  },
  {
    slug: "marco-rubio",
    name: "Marco Rubio",
    role: "Secretary of State",
    chamber: "executive",
    party: "republican",
    state: "FL",
    bio: "Secretary of State and former U.S. Senator from Florida.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.state.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "scott-bessent",
    name: "Scott Bessent",
    role: "Secretary of the Treasury",
    chamber: "executive",
    party: "republican",
    state: "SC",
    bio: "Secretary of the Treasury in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://home.treasury.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "pete-hegseth",
    name: "Pete Hegseth",
    role: "Secretary of Defense",
    chamber: "executive",
    party: "republican",
    state: "TN",
    bio: "Secretary of Defense in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.defense.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "pam-bondi",
    name: "Pam Bondi",
    role: "Attorney General",
    chamber: "executive",
    party: "republican",
    state: "FL",
    bio: "Attorney General of the United States in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.justice.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "doug-burgum",
    name: "Doug Burgum",
    role: "Secretary of the Interior",
    chamber: "executive",
    party: "republican",
    state: "ND",
    bio: "Secretary of the Interior and former Governor of North Dakota.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.doi.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "brooke-rollins",
    name: "Brooke Rollins",
    role: "Secretary of Agriculture",
    chamber: "executive",
    party: "republican",
    state: "TX",
    bio: "Secretary of Agriculture in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.usda.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "howard-lutnick",
    name: "Howard Lutnick",
    role: "Secretary of Commerce",
    chamber: "executive",
    party: "republican",
    state: "NY",
    bio: "Secretary of Commerce in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.commerce.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "lori-chavez-deremer",
    name: "Lori Chavez-DeRemer",
    role: "Secretary of Labor",
    chamber: "executive",
    party: "republican",
    state: "OR",
    bio: "Secretary of Labor and former U.S. Representative from Oregon.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.dol.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "robert-f-kennedy-jr",
    name: "Robert F. Kennedy Jr.",
    role: "Secretary of Health and Human Services",
    chamber: "executive",
    party: "other",
    state: "CA",
    bio: "Secretary of Health and Human Services in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.hhs.gov/",
    expertScore: 0.2,
    expertScoreConfidence: 0.3
  },
  {
    slug: "scott-turner",
    name: "Scott Turner",
    role: "Secretary of Housing and Urban Development",
    chamber: "executive",
    party: "republican",
    state: "TX",
    bio: "Secretary of Housing and Urban Development in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.hud.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "sean-duffy",
    name: "Sean Duffy",
    role: "Secretary of Transportation",
    chamber: "executive",
    party: "republican",
    state: "WI",
    bio: "Secretary of Transportation and former U.S. Representative from Wisconsin.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.transportation.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "chris-wright",
    name: "Chris Wright",
    role: "Secretary of Energy",
    chamber: "executive",
    party: "republican",
    state: "CO",
    bio: "Secretary of Energy in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.energy.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "linda-mcmahon",
    name: "Linda McMahon",
    role: "Secretary of Education",
    chamber: "executive",
    party: "republican",
    state: "CT",
    bio: "Secretary of Education in the Trump administration.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.ed.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "doug-collins",
    name: "Doug Collins",
    role: "Secretary of Veterans Affairs",
    chamber: "executive",
    party: "republican",
    state: "GA",
    bio: "Secretary of Veterans Affairs and former U.S. Representative from Georgia.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.va.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  },
  {
    slug: "kristi-noem",
    name: "Kristi Noem",
    role: "Secretary of Homeland Security",
    chamber: "executive",
    party: "republican",
    state: "SD",
    bio: "Secretary of Homeland Security and former Governor of South Dakota.",
    sourceProfileURL: SOURCE_URLS.whiteHouseCabinet,
    officialWebsiteURL: "https://www.dhs.gov/",
    expertScore: 0.55,
    expertScoreConfidence: 0.3
  }
].map((member) => ({
  ...member,
  officeAction:
    member.officeAction ||
    {
      type: "appointment",
      title: `Nominated for ${member.role}`,
      summary: `${member.name} was announced by the White House as the choice for ${member.role}.`,
      vote: null,
      actionDate: "2025-01-20",
      ideologicalScore: member.expertScore,
      impactScore: 0.72,
      sourceURL: SOURCE_URLS.whiteHouseCabinetNominees,
      sourcePublisher: "The White House"
    }
}));

const PRIORITY_SENATORS = [
  "Chuck Schumer",
  "Mitch McConnell",
  "John Thune",
  "John Cornyn",
  "Ted Cruz",
  "Elizabeth Warren",
  "Bernie Sanders",
  "Raphael Warnock",
  "Susan Collins",
  "Lisa Murkowski",
  "Josh Hawley",
  "Cory Booker",
  "Mark Kelly",
  "Tom Cotton"
];

const PRIORITY_REPRESENTATIVES = [
  "Mike Johnson",
  "Hakeem Jeffries",
  "Steve Scalise",
  "Alexandria Ocasio-Cortez",
  "Nancy Pelosi",
  "Marjorie Taylor Greene",
  "Jim Jordan",
  "Maxine Waters",
  "Ilhan Omar",
  "Lauren Boebert",
  "Jasmine Crockett",
  "Thomas Massie",
  "Pete Aguilar",
  "Katherine Clark"
];

async function main() {
  const supabaseUrl = process.env.SUPABASE_URL;
  const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!supabaseUrl || !serviceRoleKey) {
    throw new Error("Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY before running this script.");
  }

  console.log("Fetching real source datasets...");

  const [
    legislators,
    socialLinks,
    voteviewMembersCsv,
    senateVotesCsv,
    houseVotesCsv,
    senateRollcalls,
    houseRollcalls,
    presidentialDocs
  ] = await Promise.all([
    fetchJson(SOURCE_URLS.legislatorsCurrent),
    fetchJson(SOURCE_URLS.legislatorsSocial),
    fetchText(SOURCE_URLS.voteviewMembers),
    fetchText(SOURCE_URLS.senateVotes),
    fetchText(SOURCE_URLS.houseVotes),
    fetchJson(SOURCE_URLS.senateRollcalls).catch(() => []),
    fetchJson(SOURCE_URLS.houseRollcalls).catch(() => []),
    fetchJson(SOURCE_URLS.federalRegisterTrumpDocs).catch(() => ({ results: [] }))
  ]);

  const today = new Date();
  const socialByBioguide = buildSocialMap(socialLinks);
  const voteviewMembers = parseCsv(voteviewMembersCsv);
  const voteviewByBioguide = buildVoteviewMemberMap(voteviewMembers);

  const currentLegislators = legislators
    .map((member) => toCurrentLegislator(member, today, socialByBioguide, voteviewByBioguide))
    .filter(Boolean);

  const selectedSenators = selectLegislatorSubset(
    currentLegislators.filter((member) => member.chamber === "senate"),
    SELECTION.senate,
    PRIORITY_SENATORS
  );
  const selectedRepresentatives = selectLegislatorSubset(
    currentLegislators.filter((member) => member.chamber === "house"),
    SELECTION.house,
    PRIORITY_REPRESENTATIVES
  );

  const politicianRows = [
    ...EXECUTIVE_ROSTER.map(toExecutivePoliticianRow),
    ...selectedSenators.map(toPoliticianRow),
    ...selectedRepresentatives.map(toPoliticianRow)
  ];

  console.log(`Upserting ${politicianRows.length} politicians...`);
  const insertedPoliticians = await restUpsert(
    supabaseUrl,
    serviceRoleKey,
    "politicians",
    politicianRows,
    "slug"
  );

  const politicianBySlug = new Map(insertedPoliticians.map((row) => [row.slug, row]));

  const senateVoteRows = parseCsv(senateVotesCsv);
  const houseVoteRows = parseCsv(houseVotesCsv);
  const senateRollcallsByNumber = buildRollcallMap(senateRollcalls);
  const houseRollcallsByNumber = buildRollcallMap(houseRollcalls);

  const actionRows = [
    ...buildExecutiveActionRows(politicianBySlug, presidentialDocs?.results || []),
    ...buildLegislatorActionRows({
      selected: selectedSenators,
      politicianBySlug,
      voteRows: senateVoteRows,
      rollcallsByNumber: senateRollcallsByNumber
    }),
    ...buildLegislatorActionRows({
      selected: selectedRepresentatives,
      politicianBySlug,
      voteRows: houseVoteRows,
      rollcallsByNumber: houseRollcallsByNumber
    })
  ];

  const seededPoliticianIds = actionRows.map((row) => row.politician_id).filter(Boolean);
  const uniquePoliticianIds = [...new Set(seededPoliticianIds)];

  if (uniquePoliticianIds.length > 0) {
    console.log(`Replacing actions for ${uniquePoliticianIds.length} seeded politicians...`);
    await deleteActionsForPoliticians(supabaseUrl, serviceRoleKey, uniquePoliticianIds);
  }

  console.log(`Inserting ${actionRows.length} actions...`);
  if (actionRows.length > 0) {
    await restInsert(supabaseUrl, serviceRoleKey, "actions", actionRows);
  }

  console.log("Seed complete.");
  console.log(
    JSON.stringify(
      {
        politicians: politicianRows.length,
        executive: EXECUTIVE_ROSTER.length,
        senators: selectedSenators.length,
        representatives: selectedRepresentatives.length,
        actions: actionRows.length
      },
      null,
      2
    )
  );
}

function toExecutivePoliticianRow(member) {
  return {
    slug: member.slug,
    name: member.name,
    role: member.role,
    state: member.state || null,
    bioguide_id: null,
    voteview_icpsr: null,
    party: member.party,
    bio: member.bio,
    photo_url: null,
    source_profile_url: member.sourceProfileURL || null,
    official_website_url: member.officialWebsiteURL || null,
    chamber: member.chamber,
    current: true,
    expert_score: member.expertScore,
    expert_score_source: "initial_model_v1",
    expert_score_confidence: member.expertScoreConfidence,
    last_score_updated_at: new Date().toISOString()
  };
}

function toPoliticianRow(member) {
  return {
    slug: member.slug,
    name: member.name,
    role: member.role,
    state: member.state || null,
    bioguide_id: member.bioguideId || null,
    voteview_icpsr: member.voteviewICPSR || null,
    party: member.party,
    bio: member.bio || null,
    photo_url: null,
    source_profile_url: member.sourceProfileURL || null,
    official_website_url: member.officialWebsiteURL || null,
    chamber: member.chamber,
    current: true,
    expert_score: member.expertScore,
    expert_score_source: "initial_model_v1",
    expert_score_confidence: member.expertScoreConfidence,
    last_score_updated_at: new Date().toISOString()
  };
}

function buildExecutiveActionRows(politicianBySlug, presidentialDocs) {
  const actions = [];

  for (const official of EXECUTIVE_ROSTER) {
    const politician = politicianBySlug.get(official.slug);
    if (!politician) {
      continue;
    }

    actions.push({
      politician_id: politician.id,
      type: official.officeAction.type,
      title: official.officeAction.title,
      summary: official.officeAction.summary,
      vote: official.officeAction.vote,
      action_date: official.officeAction.actionDate,
      ideological_score: official.officeAction.ideologicalScore,
      impact_score: official.officeAction.impactScore,
      source_url: official.officeAction.sourceURL,
      source_publisher: official.officeAction.sourcePublisher
    });
  }

  const trump = politicianBySlug.get("donald-j-trump");
  if (trump) {
    const federalRegisterRows = presidentialDocs
      .filter((doc) => doc?.title && (doc?.html_url || doc?.pdf_url))
      .slice(0, 3)
      .map((doc) => ({
        politician_id: trump.id,
        type: "executive_order",
        title: compact(doc.title, 180),
        summary: compact(doc.abstract || doc.excerpts || doc.title, 240),
        vote: "issued",
        action_date: doc.publication_date || doc.public_inspection_issued_at?.slice(0, 10) || "2025-01-20",
        ideological_score: null,
        impact_score: 0.86,
        source_url: doc.html_url || doc.pdf_url,
        source_publisher: "Federal Register"
      }));
    actions.push(...federalRegisterRows);
  }

  return actions;
}

function buildLegislatorActionRows({ selected, politicianBySlug, voteRows, rollcallsByNumber }) {
  const actions = [];

  for (const member of selected) {
    const politician = politicianBySlug.get(member.slug);
    if (!politician || !member.voteviewICPSR) {
      continue;
    }

    const memberActions = buildRecentVoteActions(member, politician.id, voteRows, rollcallsByNumber);
    actions.push(...memberActions);
  }

  return actions;
}

function buildRecentVoteActions(member, politicianId, voteRows, rollcallsByNumber) {
  const joined = [];

  for (const row of voteRows) {
    const icpsr = toInteger(pick(row, ["icpsr", "icpsr_id", "member_icpsr"]));
    if (icpsr !== member.voteviewICPSR) {
      continue;
    }

    const castCode = toInteger(pick(row, ["cast_code", "castcode"]));
    const voteChoice = mapCastCode(castCode);
    if (!voteChoice) {
      continue;
    }

    const rollNumber = String(pick(row, ["rollnumber", "roll_number", "rollcall"]) || "");
    const rollcall = rollcallsByNumber.get(rollNumber);
    if (!rollcall || isProceduralRollcall(rollcall)) {
      continue;
    }

    const rawDate = pick(rollcall, ["date", "vote_date", "action_date"]);
    if (!rawDate) {
      continue;
    }

    const billNumber = pick(rollcall, ["bill_number", "billNumber"]);
    const desc = pick(rollcall, ["vote_desc", "voteDesc", "dtl_desc", "vote_question"]);
    const issue = pick(rollcall, ["crs_policy_area", "issue", "issue_code"]);
    const ideologicalScore = toNumber(pick(rollcall, ["mid_1", "nominate_mid_1"]));
    const summaryBits = [issue, desc].filter(Boolean);
    const title = compact([billNumber, desc].filter(Boolean).join(" - ") || desc || billNumber || "Congressional action", 180);
    const summary = compact(summaryBits.join(". "), 240);

    joined.push({
      politician_id: politicianId,
      type: "bill_vote",
      title,
      summary: summary || `Recorded ${voteChoice} vote by ${member.name}.`,
      vote: voteChoice,
      action_date: rawDate,
      ideological_score: clamp(ideologicalScore, -1, 1),
      impact_score: computeImpactScore(ideologicalScore),
      source_url:
        pick(rollcall, ["congress_url", "source_url", "url"]) || SOURCE_URLS.voteviewMembers,
      source_publisher:
        pick(rollcall, ["congress_url", "source_url", "url"])
          ? "Congress.gov via Voteview"
          : "Voteview",
      sort_key: new Date(rawDate).getTime()
    });
  }

  return uniqueBy(
    joined
      .sort((left, right) => right.sort_key - left.sort_key)
      .slice(0, 3)
      .map(({ sort_key, ...row }) => row),
    (row) => `${row.politician_id}:${row.title}:${row.action_date}`
  );
}

function toCurrentLegislator(member, today, socialByBioguide, voteviewByBioguide) {
  const currentTerm = latestCurrentTerm(member?.terms || [], today);
  if (!currentTerm) {
    return null;
  }

  const chamber = currentTerm.type === "sen" ? "senate" : currentTerm.type === "rep" ? "house" : null;
  if (!chamber) {
    return null;
  }

  const bioguideId = pick(member, ["id.bioguide", "id.bioguide_id"]);
  const social = socialByBioguide.get(bioguideId) || {};
  const voteview = voteviewByBioguide.get(bioguideId) || null;
  const name = member?.name?.official_full || fullNameFromMember(member);
  const district = currentTerm.district ? String(currentTerm.district) : null;
  const state = currentTerm.state || null;
  const role =
    chamber === "senate"
      ? "U.S. Senator"
      : district
        ? `U.S. Representative, ${state}-${district}`
        : "U.S. Representative";

  return {
    slug: slugify(name),
    name,
    role,
    state,
    bioguideId,
    voteviewICPSR: voteview?.icpsr || null,
    party: normalizeParty(currentTerm.party),
    bio: buildLegislatorBio(name, chamber, state, district, currentTerm.party, currentTerm.start),
    chamber,
    expertScore: voteview?.nominateDim1 ?? null,
    expertScoreConfidence: voteview?.nominateDim1 != null ? 0.65 : 0.35,
    sourceProfileURL: null,
    officialWebsiteURL: currentTerm.url || social.url || null
  };
}

function latestCurrentTerm(terms, today) {
  return [...terms]
    .reverse()
    .find((term) => {
      const start = new Date(term.start);
      const end = new Date(term.end);
      return start <= today && today <= end;
    });
}

function buildLegislatorBio(name, chamber, state, district, party, startDate) {
  const chamberText = chamber === "senate" ? "senator" : "representative";
  const districtText = district ? ` for ${state}-${district}` : ` from ${state}`;
  const partyText = party ? `${party} ` : "";
  const startText = startDate ? ` Current term began ${startDate}.` : "";
  return `${name} is a current ${partyText}${chamberText}${districtText}.${startText}`.trim();
}

function buildVoteviewMemberMap(rows) {
  const grouped = new Map();

  for (const row of rows) {
    const bioguideId = pick(row, ["bioguide_id", "bioguide"]);
    if (!bioguideId) {
      continue;
    }

    const chamber = normalizeVoteviewChamber(pick(row, ["chamber"]));
    if (!chamber || !["house", "senate"].includes(chamber)) {
      continue;
    }

    const congress = toInteger(pick(row, ["congress"]));
    const nominateDim1 = toNumber(pick(row, ["nominate_dim1", "nominate_dim1", "nominate_dimension_1"]));
    const record = {
      bioguideId,
      icpsr: toInteger(pick(row, ["icpsr"])),
      congress,
      chamber,
      nominateDim1: nominateDim1 == null ? null : clamp(nominateDim1, -1, 1)
    };

    const previous = grouped.get(bioguideId);
    if (!previous || record.congress > previous.congress) {
      grouped.set(bioguideId, record);
    }
  }

  return grouped;
}

function selectLegislatorSubset(candidates, targetCount, priorityNames) {
  const byName = new Map(candidates.map((member) => [member.name.toLowerCase(), member]));
  const selected = [];
  const seen = new Set();

  for (const name of priorityNames) {
    const match = byName.get(name.toLowerCase());
    if (match && !seen.has(match.slug)) {
      selected.push(match);
      seen.add(match.slug);
    }
  }

  const remaining = candidates.filter((member) => !seen.has(member.slug));
  const independents = remaining.filter((member) => member.party === "independent");
  const democrats = remaining.filter((member) => member.party === "democrat");
  const republicans = remaining.filter((member) => member.party === "republican");
  const others = remaining.filter((member) => !["democrat", "republican", "independent"].includes(member.party));

  const capacity = Math.max(0, targetCount - selected.length);
  const independentTarget = Math.min(independents.length, capacity > 20 ? 2 : 1);
  const majorPartyTarget = Math.max(0, capacity - independentTarget);
  const democratTarget = Math.ceil(majorPartyTarget / 2);
  const republicanTarget = Math.floor(majorPartyTarget / 2);

  pushDistributed(selected, seen, democrats, democratTarget);
  pushDistributed(selected, seen, republicans, republicanTarget);
  pushDistributed(selected, seen, independents, independentTarget);
  pushDistributed(selected, seen, others, Math.max(0, targetCount - selected.length));

  if (selected.length < targetCount) {
    pushDistributed(
      selected,
      seen,
      candidates.filter((member) => !seen.has(member.slug)),
      targetCount - selected.length
    );
  }

  return selected.slice(0, targetCount);
}

function pushDistributed(target, seen, source, count) {
  if (count <= 0 || source.length === 0) {
    return;
  }

  const pool = [...source].sort((left, right) => {
    const leftScore = left.expertScore ?? 0;
    const rightScore = right.expertScore ?? 0;
    return leftScore - rightScore;
  });

  const order = [];
  let low = 0;
  let high = pool.length - 1;
  const mid = Math.floor(pool.length / 2);
  const usedIndexes = new Set();

  const pushIndex = (index) => {
    if (index < 0 || index >= pool.length || usedIndexes.has(index)) {
      return;
    }
    usedIndexes.add(index);
    order.push(pool[index]);
  };

  pushIndex(mid);

  while (low <= high) {
    pushIndex(low);
    pushIndex(high);
    low += 1;
    high -= 1;
  }

  let remaining = count;

  for (const member of order) {
    if (remaining <= 0) {
      break;
    }
    if (!seen.has(member.slug)) {
      target.push(member);
      seen.add(member.slug);
      remaining -= 1;
    }
  }
}

function buildRollcallMap(rawRollcalls) {
  const rollcalls = Array.isArray(rawRollcalls?.results) ? rawRollcalls.results : Array.isArray(rawRollcalls) ? rawRollcalls : [];
  return new Map(rollcalls.map((row) => [String(pick(row, ["rollnumber", "roll_number", "rollcall"]) || ""), row]));
}

function buildSocialMap(socialRows) {
  const rows = Array.isArray(socialRows) ? socialRows : [];
  const map = new Map();

  for (const row of rows) {
    const bioguideId = pick(row, ["id.bioguide", "id.bioguide_id", "bioguide", "bioguide_id"]);
    if (!bioguideId) {
      continue;
    }
    map.set(bioguideId, row);
  }

  return map;
}

function normalizeParty(value) {
  const lower = String(value || "").trim().toLowerCase();
  if (lower.startsWith("dem")) {
    return "democrat";
  }
  if (lower.startsWith("rep")) {
    return "republican";
  }
  if (lower.startsWith("ind")) {
    return "independent";
  }
  return "other";
}

function normalizeVoteviewChamber(value) {
  const lower = String(value || "").trim().toLowerCase();
  if (lower === "house") {
    return "house";
  }
  if (lower === "senate") {
    return "senate";
  }
  if (lower === "president") {
    return "executive";
  }
  return null;
}

function fullNameFromMember(member) {
  const first = member?.name?.first || "";
  const middle = member?.name?.middle || "";
  const last = member?.name?.last || "";
  const suffix = member?.name?.suffix || "";
  return [first, middle, last, suffix].filter(Boolean).join(" ").trim();
}

function slugify(value) {
  return String(value || "")
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

function mapCastCode(code) {
  if ([1, 2, 3].includes(code)) {
    return "yes";
  }
  if ([4, 5, 6].includes(code)) {
    return "no";
  }
  if ([7, 8, 9].includes(code)) {
    return "abstain";
  }
  return null;
}

function isProceduralRollcall(rollcall) {
  const text = [
    pick(rollcall, ["vote_question"]),
    pick(rollcall, ["vote_desc"]),
    pick(rollcall, ["dtl_desc"])
  ]
    .filter(Boolean)
    .join(" ")
    .toLowerCase();

  return /(quorum|adjourn|table|motion to reconsider|journal|ordering the previous question)/.test(text);
}

function computeImpactScore(ideologicalScore) {
  const abs = Math.abs(Number(ideologicalScore) || 0);
  return clamp(Number((0.35 + abs * 0.55).toFixed(3)), 0, 1);
}

function pick(record, paths) {
  for (const path of paths) {
    const value = get(record, path);
    if (value !== undefined && value !== null && value !== "") {
      return value;
    }
  }
  return null;
}

function get(record, path) {
  return String(path)
    .split(".")
    .reduce((value, key) => (value && typeof value === "object" ? value[key] : undefined), record);
}

function toInteger(value) {
  const parsed = Number.parseInt(String(value ?? ""), 10);
  return Number.isFinite(parsed) ? parsed : null;
}

function toNumber(value) {
  const parsed = Number.parseFloat(String(value ?? ""));
  return Number.isFinite(parsed) ? parsed : null;
}

function clamp(value, min, max) {
  if (value == null || Number.isNaN(value)) {
    return null;
  }
  return Math.min(max, Math.max(min, value));
}

function compact(value, maxLength) {
  const text = String(value || "").replace(/\s+/g, " ").trim();
  if (!text) {
    return "";
  }
  if (text.length <= maxLength) {
    return text;
  }
  return `${text.slice(0, Math.max(0, maxLength - 1)).trimEnd()}...`;
}

function uniqueBy(values, keyFn) {
  const seen = new Set();
  return values.filter((value) => {
    const key = keyFn(value);
    if (seen.has(key)) {
      return false;
    }
    seen.add(key);
    return true;
  });
}

async function fetchJson(url) {
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(`Failed to fetch JSON from ${url}: ${response.status}`);
  }
  return response.json();
}

async function fetchText(url) {
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(`Failed to fetch text from ${url}: ${response.status}`);
  }
  return response.text();
}

async function restUpsert(supabaseUrl, serviceRoleKey, table, rows, onConflict) {
  const response = await fetch(
    `${supabaseUrl}/rest/v1/${table}?on_conflict=${encodeURIComponent(onConflict)}`,
    {
      method: "POST",
      headers: buildSupabaseHeaders(serviceRoleKey, {
        Prefer: "resolution=merge-duplicates,return=representation"
      }),
      body: JSON.stringify(rows)
    }
  );

  if (!response.ok) {
    throw new Error(`Supabase upsert failed for ${table}: ${response.status} ${await response.text()}`);
  }

  return response.json();
}

async function restInsert(supabaseUrl, serviceRoleKey, table, rows) {
  const response = await fetch(`${supabaseUrl}/rest/v1/${table}`, {
    method: "POST",
    headers: buildSupabaseHeaders(serviceRoleKey, {
      Prefer: "return=representation"
    }),
    body: JSON.stringify(rows)
  });

  if (!response.ok) {
    throw new Error(`Supabase insert failed for ${table}: ${response.status} ${await response.text()}`);
  }

  return response.json();
}

async function deleteActionsForPoliticians(supabaseUrl, serviceRoleKey, politicianIds) {
  for (const chunk of chunkArray(politicianIds, 25)) {
    const encoded = chunk.join(",");
    const response = await fetch(`${supabaseUrl}/rest/v1/actions?politician_id=in.(${encoded})`, {
      method: "DELETE",
      headers: buildSupabaseHeaders(serviceRoleKey, {
        Prefer: "return=minimal"
      })
    });

    if (!response.ok) {
      throw new Error(`Failed deleting existing actions: ${response.status} ${await response.text()}`);
    }
  }
}

function chunkArray(values, size) {
  const chunks = [];
  for (let index = 0; index < values.length; index += size) {
    chunks.push(values.slice(index, index + size));
  }
  return chunks;
}

function buildSupabaseHeaders(serviceRoleKey, extra = {}) {
  return {
    apikey: serviceRoleKey,
    Authorization: `Bearer ${serviceRoleKey}`,
    "Content-Type": "application/json",
    ...extra
  };
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let value = "";
  let inQuotes = false;

  for (let index = 0; index < text.length; index += 1) {
    const char = text[index];
    const next = text[index + 1];

    if (char === '"') {
      if (inQuotes && next === '"') {
        value += '"';
        index += 1;
      } else {
        inQuotes = !inQuotes;
      }
      continue;
    }

    if (char === "," && !inQuotes) {
      row.push(value);
      value = "";
      continue;
    }

    if ((char === "\n" || char === "\r") && !inQuotes) {
      if (char === "\r" && next === "\n") {
        index += 1;
      }
      row.push(value);
      value = "";
      if (row.some((cell) => cell !== "")) {
        rows.push(row);
      }
      row = [];
      continue;
    }

    value += char;
  }

  if (value.length > 0 || row.length > 0) {
    row.push(value);
    rows.push(row);
  }

  const [headerRow, ...bodyRows] = rows;
  const headers = (headerRow || []).map((header) => header.trim());

  return bodyRows.map((cells) => {
    const record = {};
    headers.forEach((header, index) => {
      record[header] = cells[index] ?? "";
    });
    return record;
  });
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
