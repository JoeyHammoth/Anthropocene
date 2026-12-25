# GitHub repository setup research

**Scope:** Primary-source findings used to configure this repository's
community health files, automation, GitHub Pages, dependency updates,
branch controls, and Projects v2 workflow.

## Findings

- GitHub recognizes repository-specific community-health files in the
  `.github`, repository root, or `docs` locations, with repository files
  taking precedence over account defaults. This project already keeps
  its policies in the root; issue and pull-request templates belong in
  `.github/`.
- A custom GitHub Pages workflow builds an artifact and deploys it with
  the Pages actions. The deploy job needs `pages: write` and
  `id-token: write`, and should depend on the build job.
- The repository's Pages publishing source must be configured as
  `workflow` before `configure-pages` can discover the site.
- `GITHUB_TOKEN` permissions should be narrowed to the minimum needed by
  each workflow/job. Project mutations require a token with Projects
  write access; this repository's project automation is isolated from
  ordinary CI permissions.
- Dependabot configuration uses version `2`, ecosystem entries,
  manifest directories, and a schedule. At this initial stage, the repo
  has no package manifests, so version updates are configured for GitHub
  Actions; package ecosystems should be added when their manifests land.
- Projects v2 supports custom fields and GraphQL automation. The
  project is linked to this repository, and its label-derived fields
  follow the MoSCoW, phase, and persona taxonomy in
  `docs/planning/03-agile-github-workflow.md`.
- Branch protection can require pull requests and status checks, disable
  force pushes/deletion, and optionally require reviews. A review count
  that cannot be met by the current maintainer set would block delivery,
  so review thresholds must reflect the available maintainers until the
  project grows.

## Primary sources

1. GitHub Docs, [Creating a default community health file](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file).
2. GitHub Docs, [Using custom workflows with GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).
3. GitHub REST API, [Create a GitHub Pages site](https://docs.github.com/en/rest/pages/pages#create-a-github-pages-site).
4. GitHub Docs, [Use `GITHUB_TOKEN` for authentication in workflows](https://docs.github.com/en/actions/tutorials/authenticate-with-github_token).
5. GitHub Docs, [Dependabot options reference](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference).
6. GitHub Docs, [About Projects](https://docs.github.com/en/issues/planning-and-tracking-with-projects/learning-about-projects/about-projects) and [Using the API to manage Projects](https://docs.github.com/en/issues/planning-and-tracking-with-projects/automating-your-project/using-the-api-to-manage-projects).
7. GitHub Docs, [About protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches).
