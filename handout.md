# Platform Engineer Exercise: "Works in dev, crashes in prod"

**Time:** about 20 minutes, followed by questions from the panel.
**Format:** You drive. Think out loud. We care about *how* you work the problem much more than whether you reach a particular answer.

---

## The situation

You're on the platform team's on-call rotation. This message lands in your channel:

> **#platform-oncall** · Mon 15:02 UTC
> **statements-team:** We're launching the new **statements-api** to customers at 16:30 UTC today. It's been running fine in dev for almost a week. We deployed it to prod about 20 minutes ago and the pods keep crashing on startup. Nothing changed between the dev and prod builds, it's the same image. Can you help us figure out what's going on in prod?

## What the service does

`statements-api` renders customer statements. On startup it:

1. loads PDF templates from an **Azure Blob Storage** container, then
2. opens a connection pool to **Azure Database for PostgreSQL**.

If either step fails, the app exits.

## What you have

| | |
|---|---|
| **Clusters** | `aks-dev-eus2` and `aks-prod-eus2` (AKS). Your `kubectl` context is already set to **prod**, with cluster-admin. |
| **Namespace** | `statements` (same name in both clusters) |
| **Deployment tooling** | Argo CD syncs the Kubernetes manifests from the GitOps repo (Kustomize: `base/` plus `overlays/dev` and `overlays/prod`). |
| **Secrets** | DB credentials and the ingress TLS certificate are stored in Azure Key Vault and synced into the cluster (External Secrets, AKS app routing). Assume that part works. |
| **Azure resources** | Managed with Terraform in the infra repo (`envs/dev`, `envs/prod`). Applies run from a pipeline when a PR merges. |
| **Repos** | `platform-gitops/` and `platform-infra/`, both open in front of you. |
| **CLIs available** | `kubectl`, `argocd`, `az` (read access to the subscription), `terraform`, `git`, `kubectl kustomize` |

## How this works

- **You tell the interviewer which command you want to run, and they will show you the output.** Treat it as your terminal. If you ask for something sensible, you'll get a realistic answer.
- You can **read any file** in either repo.
- You **cannot push to `main` directly** and you can't change Azure by hand in this exercise. When you know what to change, tell us the file and the change (or edit the file on screen) and say how you'd ship it.
- You may ask the interviewers questions as if they were your teammates. "Is there customer impact right now?" is a fair question.
- It's fine to say "I'd look that up." It's not fine to stay silent. Narrate what you're thinking, even when you're unsure.

## Your goal

1. Work out why `statements-api` crashes in prod when it works in dev.
2. Decide what to do about it, in what order, and why.
3. Get the service up and healthy in prod before the 16:30 launch.

At the end we'll ask how you'd keep this class of problem from reaching prod again.

**Start whenever you're ready. Your first move is yours.**
