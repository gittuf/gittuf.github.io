---
title: Post-Quantum Cryptography in gittuf
parent: 2. gittuf for Consumers
layout: default
nav_order: 2
permalink: /documentation/consumers/pqc
---

# Post-Quantum Cryptography in gittuf

Given the migration to post-quantum cryptography (PQC) is occurring worldwide,
supporting PQC ciphers is becoming more important by the day. As a short, TL;DR
answer:

**gittuf supports using post-quantum ciphers in protecting Git repositories. You
may use either exclusively PQC ciphers, or a mix of PQC and classical ones.**

For those interested in the details, we now describe the details of gittuf's PQC
support. There are two parts to this with respect to gittuf: PQC support in
gittuf metadata, and PQC support in Git commits.

## gittuf Metadata and Attestations

gittuf utilizes its own metadata to encode data such as the root of trust,
policy files, etc. There are two aspects to gittuf metadata in which ciphers
are used:

- defining the keys that are authorized to make changes to gittuf metadata or
  sign commits/RSL entries, and
- signing the gittuf metadata itself

Both of these operations support using PQC ciphers. Authorization attestations
to approve changes to the repository may also be signed using PQC keys.

## Git Commit Signatures

gittuf also utilizes commit signatures on RSL entries and commits (in the case
of file policies). Since Git controls signing of commits through the `git`
binary, you may specify your PQC key as you would any other signing key in your
Git config or commands.

When gittuf verifies the signatures of these commits, depending on the type of
[storage backend] you use, gittuf will either have `git` verify the signature
or `go-git`, both of which either pass through to other tools or support PQC
themselves.

## Types of PQC Ciphers Supported

gittuf utilizes the underlying _type_ of key's tool to validate signatures (e.g.
OpenSSH is used to verify `ssh` keys, etc.) Currently, the only widely-deployed
key type that we know of is the [mldsa44-ed25519] composite key type, supported
by OpenSSH. As more types of PQC keys are added, the underlying tools used by
gittuf should accommodate these new keys, and will update gittuf if needed to
support these ciphers.

[storage backend]: /documentation/consumers/verifying#performance-optimization
[mldsa44-ed25519]: https://www.openssh.org/txt/release-10.4
